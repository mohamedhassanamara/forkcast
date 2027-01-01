#!/usr/bin/env python3
"""Build what the photo recognizer needs.

  assets/ml/photo_foods.json  the foods it can name, and the food each one uses
  assets/ml/photo_foods.bin   one int8 text vector per wording, in the same order

The model compares a photo with these vectors, so a food is added by adding a
line to tool/photo_foods.txt (or a label in tool/dish_foods.txt) and running:

  python3 -m venv .venv && .venv/bin/pip install open_clip_torch timm
  .venv/bin/python tool/build_photo_index.py

With --model it also rebuilds assets/ml/pe_core_s.tflite (needs litert-torch).
"""
import json
import os
import sys

import open_clip
import torch

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ML = os.path.join(ROOT, 'assets', 'ml')
MODEL = 'PE-Core-S-16-384'
PROMPTS = ['a photo of {}.', 'a photo of {}, a type of food.', 'a close-up photo of {}.', '{} on a plate.', '{} in a bowl.', 'a hand holding {}.', 'homemade {}.']

# A stand-in is mostly a rare regional dish: on a close call it gives way to a
# common food by this much (in the model's own scale). Measured on Food-101:
# first guess right 63% -> 68%, fruit and vegetables unchanged.
RARE = 1.0
# Stand-ins that people do eat often.
FAMILIAR = {
    'Couscous', 'Tajine', 'Shakshouka', 'Lablabi', 'Harira', 'Bambalouni', 'Ghoriba', 'Zaalouk', 'Fattoush',
    'Shawarma', 'Kofta', 'Mulukhiyah', 'Assidat Zgougou', 'Briouat', 'Börek', 'Sfenj', 'Pastilla', 'Kanafeh',
    'Muhallebi', 'Ful medames', 'Khubz', 'Mandi', 'Maqluba', 'Spaghetti', 'Carbonara', 'Meatball',
    'Fried fish', 'Fried chicken', 'Sandwich', 'Cheese sandwich', 'Breakfast sandwich', 'Wrap',
    'Butter chicken', 'Tandoori chicken', 'Satay', 'Garlic butter shrimp', 'Panna cotta', 'Pastel de nata',
    'Pastry', 'Potato wedges', 'Croquette', 'Lobster roll', 'Cronut', 'Parfait',
    'Pastrami on rye', 'Bouillabaisse', 'Arancini', 'Tempura', 'Udon', 'Chana masala', 'Muesli',
}


def lines(name):
    for line in open(os.path.join(ROOT, 'tool', name), encoding='utf-8'):
        if line.strip() and not line.startswith('#'):
            yield [p.strip() for p in line.rstrip('\n').split('|')]


def load_foods():
    """[name, source_ref, stand-in, wordings]; the first use of a name wins."""
    refs = {f['name']: f['source_ref'] for f in json.load(open(os.path.join(ROOT, 'assets', 'db', 'foods.json'), encoding='utf-8'))['foods']}
    out, seen = [], set()

    def add(name, food, stand_in, others):
        if food not in refs:
            sys.exit('No such food: %s' % food)
        if name.lower() not in seen:
            seen.add(name.lower())
            out.append((name, refs[food], stand_in, [name] + others))

    for name, food, *rest in lines('photo_foods.txt'):
        add(name, food, False, rest[0].split(';') if rest else [])
    for food, _, labels in lines('dish_foods.txt'):
        for label in filter(None, labels.split(';')):
            add(label.lstrip('~'), food, label.startswith('~'), [])
    return out


def write_index(model):
    foods = load_foods()
    unknown = FAMILIAR - {f[0] for f in foods if f[2]}
    if unknown:
        sys.exit('Not a stand-in: %s' % sorted(unknown))
    words = [(i, w) for i, f in enumerate(foods) for w in f[3]]
    tok = open_clip.get_tokenizer(MODEL)
    total = 0
    with torch.no_grad():
        for prompt in PROMPTS:
            v = torch.cat([model.encode_text(tok([prompt.format(w) for _, w in words[i:i + 128]])) for i in range(0, len(words), 128)])
            total = total + v / v.norm(dim=-1, keepdim=True)
    v = total / total.norm(dim=-1, keepdim=True)
    step = float(v.abs().max()) / 127
    with open(os.path.join(ML, 'photo_foods.bin'), 'wb') as f:
        f.write((v / step).round().to(torch.int8).numpy().tobytes())
    with open(os.path.join(ML, 'photo_foods.json'), 'w', encoding='utf-8') as f:
        json.dump({
            'dim': v.shape[1],
            'step': step,
            'scale': model.logit_scale.exp().item(),
            'rare': RARE,
            'foods': [[n, r, 1 if n in FAMILIAR else 2] if s else [n, r] for n, r, s, _ in foods],
            'words': [i for i, _ in words],
        }, f, ensure_ascii=False, separators=(',', ':'))
    print('%d foods, %d wordings' % (len(foods), len(words)))


def write_model(model):
    import litert_torch
    from litert_quantizer import quantizer, recipe

    class Visual(torch.nn.Module):
        def __init__(self):
            super().__init__()
            self.v = model.visual

        def forward(self, x):  # 1, 384, 384, 3 with values 0..255
            f = self.v(x.permute(0, 3, 1, 2) / 127.5 - 1.0)
            return f / f.norm(dim=-1, keepdim=True)

    full = os.path.join(ML, 'full.tflite')
    litert_torch.convert(Visual().eval(), (torch.rand(1, 384, 384, 3) * 255,)).export(full)
    # Weights to 8 bits, except a product the runtime only takes in floats.
    rules = recipe.dynamic_wi8_afp32() + [{'regex': '.*', 'operation': 'BATCH_MATMUL', 'algorithm_key': 'no_quantize', 'op_config': {}}]
    q = quantizer.Quantizer(full, rules)
    q.quantize().export_model(os.path.join(ML, 'pe_core_s.tflite'), overwrite=True)
    os.remove(full)


if __name__ == '__main__':
    net = open_clip.create_model(MODEL, pretrained='meta').eval()
    write_index(net)
    if '--model' in sys.argv:
        write_model(net)
