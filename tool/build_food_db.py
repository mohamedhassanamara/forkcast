#!/usr/bin/env python3
"""Build Forkcast's verified local food database from USDA FoodData Central.

Usage (from the project root):
    python3 -I tool/build_food_db.py            # build assets/db/foods.json
    python3 -I tool/build_food_db.py --resolve  # re-resolve food_selection.yaml
                                                # from food_selection_queries.txt

Data: USDA FoodData Central "SR Legacy" (April 2018) for single foods and
"FNDDS" (October 2024) for prepared dishes, both public domain / CC0. Dishes and
their photo names are listed in tool/dish_foods.txt. Afterwards run
tool/build_photo_index.py.
Downloads are cached in tool/.cache/ (git-ignored). Standard library only.
"""

import csv
import datetime
import io
import json
import os
import re
import sys
import urllib.request
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CACHE = os.path.join(ROOT, 'tool', '.cache')
SELECTION = os.path.join(ROOT, 'tool', 'food_selection.yaml')
QUERIES = os.path.join(ROOT, 'tool', 'food_selection_queries.txt')
OUT_JSON = os.path.join(ROOT, 'assets', 'db', 'foods.json')
DISHES = os.path.join(ROOT, 'tool', 'dish_foods.txt')
OUT_SOURCES = os.path.join(ROOT, 'assets', 'db', 'SOURCES.md')

SR_NAME = 'FoodData_Central_sr_legacy_food_csv_2018-04'
SR_URL = 'https://fdc.nal.usda.gov/fdc-datasets/%s.zip' % SR_NAME

FNDDS_NAME = 'FoodData_Central_survey_food_csv_2024-10-31'
FNDDS_URL = 'https://fdc.nal.usda.gov/fdc-datasets/%s.zip' % FNDDS_NAME

# FDC nutrient id -> (catalog key, factor to catalog unit). Earlier ids win.
NUTRIENTS = {
    'energy_kcal': [(1008, 1.0), (2048, 1.0), (2047, 1.0)],
    'protein_g': [(1003, 1.0)],
    'carbs_g': [(1005, 1.0), (1050, 1.0)],
    'fiber_g': [(1079, 1.0)],
    'sugars_g': [(2000, 1.0), (1063, 1.0)],
    'added_sugars_g': [(1235, 1.0)],
    'fat_g': [(1004, 1.0)],
    'sat_fat_g': [(1258, 1.0)],
    'mono_fat_g': [(1292, 1.0)],
    'poly_fat_g': [(1293, 1.0)],
    'cholesterol_mg': [(1253, 1.0)],
    'alcohol_g': [(1018, 1.0)],
    'water_g': [(1051, 1.0)],
    'caffeine_mg': [(1057, 1.0)],
    'sodium_mg': [(1093, 1.0)],
    'potassium_mg': [(1092, 1.0)],
    'calcium_mg': [(1087, 1.0)],
    'iron_mg': [(1089, 1.0)],
    'magnesium_mg': [(1090, 1.0)],
    'zinc_mg': [(1095, 1.0)],
    'phosphorus_mg': [(1091, 1.0)],
    'selenium_mcg': [(1103, 1.0)],
    'copper_mg': [(1098, 1.0)],
    'manganese_mg': [(1101, 1.0)],
    'iodine_mcg': [(1100, 1.0)],
    'vitamin_a_mcg_rae': [(1106, 1.0)],
    'vitamin_c_mg': [(1162, 1.0)],
    'vitamin_d_mcg': [(1114, 1.0)],
    'vitamin_e_mg': [(1109, 1.0)],
    'vitamin_k_mcg': [(1185, 1.0)],
    'thiamin_mg': [(1165, 1.0)],
    'riboflavin_mg': [(1166, 1.0)],
    'niacin_mg': [(1167, 1.0)],
    'pantothenic_acid_mg': [(1170, 1.0)],
    'vitamin_b6_mg': [(1175, 1.0)],
    'folate_mcg_dfe': [(1190, 1.0)],
    'vitamin_b12_mcg': [(1178, 1.0)],
    'choline_mg': [(1180, 1.0)],
}


def ensure_dataset(name, url):
    os.makedirs(CACHE, exist_ok=True)
    folder = os.path.join(CACHE, name, name)
    if os.path.exists(os.path.join(folder, 'food_nutrient.csv')):
        return folder
    zpath = os.path.join(CACHE, name + '.zip')
    if not os.path.exists(zpath):
        print('Downloading', url)
        with urllib.request.urlopen(url, timeout=300) as r, open(zpath, 'wb') as f:
            f.write(r.read())
    with zipfile.ZipFile(zpath) as z:
        z.extractall(os.path.join(CACHE, name))
    return folder


def read_csv(folder, name):
    with open(os.path.join(folder, name), newline='', encoding='utf-8') as f:
        yield from csv.DictReader(f)


LINE = re.compile(r'^\s*-\s*\{(.*)\}\s*$')
FIELD = re.compile(r'(\w+):\s*("(?:[^"\\]|\\.)*"|[^,]+)')


def load_selection():
    out = []
    for line in open(SELECTION, encoding='utf-8'):
        m = LINE.match(line)
        if not m:
            continue
        item = {}
        for k, v in FIELD.findall(m.group(1)):
            v = v.strip()
            item[k] = v[1:-1] if v.startswith('"') else v
        item['fdc'] = int(item['fdc'])
        out.append(item)
    return out


def resolve(folder):
    """Resolve query lines (group|name|description tokens[|index]) to FDC ids."""
    foods = [(r['fdc_id'], r['description']) for r in read_csv(folder, 'food.csv')]
    exact = {d.lower(): (i, d) for i, d in foods}
    rows = []
    for line in open(QUERIES, encoding='utf-8'):
        line = line.rstrip('\n')
        if not line.strip() or line.startswith('#'):
            continue
        parts = line.split('|')
        group, name, q = parts[0], parts[1], parts[2]
        idx = int(parts[3]) if len(parts) > 3 else 0
        if q.lower() in exact and idx == 0:
            fid, desc = exact[q.lower()]
        else:
            toks = [t.strip() for t in q.lower().split(',') if t.strip()]
            hits = sorted((f for f in foods if all(t in f[1].lower() for t in toks)), key=lambda f: len(f[1]))
            if len(hits) <= idx:
                print('MISS', name, '::', q)
                continue
            fid, desc = hits[idx]
        rows.append((group, name, fid, desc))
    with open(SELECTION, 'w', encoding='utf-8') as f:
        f.write('# Curated food selection for tool/build_food_db.py.\n')
        f.write('# One food per line: {fdc: <FDC id>, name: "<display name>", group: <group>, desc: "<USDA description>"}\n')
        f.write('foods:\n')
        for g, n, i, d in rows:
            f.write('  - {fdc: %s, name: "%s", group: %s, desc: "%s"}\n' % (i, n.replace('"', "'"), g, d.replace('"', "'")))
    print('Resolved', len(rows), 'foods')


def fmt_amount(a):
    try:
        x = float(a)
    except ValueError:
        return a
    if abs(x - round(x)) < 1e-9:
        return str(int(round(x)))
    for frac, s in ((0.25, '1/4'), (0.5, '1/2'), (0.75, '3/4'), (1 / 3, '1/3'), (2 / 3, '2/3')):
        if abs(x - frac) < 0.01:
            return s
    return ('%.2f' % x).rstrip('0').rstrip('.')


def load_dishes(folder):
    """The dishes to add."""
    rows = [(int(r['fdc_id']), r['description']) for r in read_csv(folder, 'food.csv')]
    exact = {d: i for i, d in rows}
    selection = []
    for line in open(DISHES, encoding='utf-8'):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        name, query, _ = line.split('|')
        if query != '=':
            fid = exact.get(query)
            if fid is None:
                parts = [p.strip().lower() for p in query.split(' ; ')]
                hits = [(len(d), i) for i, d in rows if d.lower().startswith(parts[0]) and all(p in d.lower() for p in parts)]
                if not hits:
                    sys.exit('No FNDDS food for "%s": %s' % (name, query))
                fid = min(hits)[1]
            selection.append({'fdc': fid, 'name': name, 'group': 'dish'})
    return selection


def read_foods(folder, selection, release):
    wanted = {s['fdc'] for s in selection}
    descriptions = {int(r['fdc_id']): r['description'] for r in read_csv(folder, 'food.csv') if int(r['fdc_id']) in wanted}
    missing = wanted - set(descriptions)
    if missing:
        sys.exit('FDC ids not found in %s: %s' % (release, sorted(missing)))

    raw = {}
    for r in read_csv(folder, 'food_nutrient.csv'):
        fid = int(r['fdc_id'])
        if fid in wanted and r['amount'] != '':
            raw.setdefault(fid, {})[int(r['nutrient_id'])] = float(r['amount'])

    # SR Legacy lists nutrients by id, FNDDS by the older nutrient number.
    by_number = {int(r['nutrient_nbr']): int(r['id']) for r in read_csv(folder, 'nutrient.csv') if r['nutrient_nbr'].isdigit()}
    if release == 'FNDDS':
        raw = {f: {by_number[n]: v for n, v in values.items() if n in by_number} for f, values in raw.items()}

    units = {r['id']: r['name'] for r in read_csv(folder, 'measure_unit.csv')}
    portions = {}
    for r in read_csv(folder, 'food_portion.csv'):
        fid = int(r['fdc_id'])
        if fid not in wanted or not r['gram_weight']:
            continue
        unit = units.get(r['measure_unit_id'], '')
        unit = '' if unit in ('undetermined', '') else unit
        desc = (r['portion_description'] or r['modifier'] or '').strip()
        label = ' '.join(x for x in (fmt_amount(r['amount']) if r['amount'] else '', unit, desc) if x).strip()
        label = re.sub(r'\s+', ' ', label)
        grams = round(float(r['gram_weight']), 1)
        if not label or grams <= 0:
            continue
        if label == 'Quantity not specified':
            # What USDA assumes when someone doesn't say how much: the best first guess.
            portions.setdefault(fid, []).insert(0, {'label': '1 typical serving', 'grams': grams})
        else:
            portions.setdefault(fid, []).append({'label': label, 'grams': grams})

    foods = []
    for s in selection:
        fid = s['fdc']
        values = raw.get(fid, {})
        nutrients = {}
        for key, candidates in NUTRIENTS.items():
            v = None
            for nid, factor in candidates:
                if nid in values:
                    v = round(values[nid] * factor, 4)
                    break
            nutrients[key] = v
        seen = set()
        ps = []
        for p in portions.get(fid, []):
            if p['label'] in seen:
                continue
            seen.add(p['label'])
            ps.append(p)
        foods.append({
            'id': 'usda:%d' % fid,
            'fdc_id': fid,
            'name': s['name'],
            'description': descriptions[fid],
            'group': s.get('group', 'other'),
            'source': 'usda',
            'source_ref': 'FDC %d (%s)' % (fid, release),
            'nutrients_per_100g': nutrients,
            'portions': ps[:8],
        })
    return foods


def build():
    dishes = load_dishes(ensure_dataset(FNDDS_NAME, FNDDS_URL))
    single = read_foods(ensure_dataset(SR_NAME, SR_URL), load_selection(), 'SR Legacy')
    foods = single + read_foods(ensure_dataset(FNDDS_NAME, FNDDS_URL), dishes, 'FNDDS')
    doc = {
        'schema': 'forkcast.fooddb.v1',
        'generated_at': datetime.date.today().isoformat(),
        'sources': [{
            'name': 'USDA FoodData Central — SR Legacy',
            'version': '2018-04',
            'url': SR_URL,
            'license': 'Public domain (CC0 1.0)',
        }, {
            'name': 'USDA FoodData Central — FNDDS 2021-2023',
            'version': '2024-10',
            'url': FNDDS_URL,
            'license': 'Public domain (CC0 1.0)',
        }],
        'foods': foods,
    }
    os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
    with open(OUT_JSON, 'w', encoding='utf-8') as f:
        json.dump(doc, f, ensure_ascii=False, separators=(',', ':'))
    print('Wrote %d foods to %s' % (len(foods), os.path.relpath(OUT_JSON, ROOT)))
    write_sources(len(single), len(dishes))


def write_sources(n, dishes):
    dri = json.load(open(os.path.join(ROOT, 'assets', 'db', 'dri.json'), encoding='utf-8'))
    lines = [
        '# Data sources and licences',
        '',
        '## Food composition — `foods.json`',
        '',
        '- **USDA FoodData Central, SR Legacy** (release April 2018). U.S. Department of Agriculture, Agricultural Research Service.',
        '  Public domain under CC0 1.0. %s' % SR_URL,
        '- %d foods selected in `tool/food_selection.yaml`; values are per 100 g edible portion; a missing value is `null` (unknown), never 0.' % n,
        '- **USDA FoodData Central, FNDDS 2021-2023** (release October 2024), public domain under CC0 1.0. %s' % FNDDS_URL,
        '- %d prepared dishes selected in `tool/dish_foods.txt`. USDA calculates these from typical recipes, so a real plate can differ.' % dishes,
        '- Household portions come from the `food_portion` tables with their gram weights.',
        '- Generated by `tool/build_food_db.py` on %s.' % datetime.date.today().isoformat(),
        '- CIQUAL (ANSES, Etalab Open Licence) was considered for Tunisian items such as harissa, but its download moved to a',
        '  research Dataverse that does not allow scripted access; harissa is represented by USDA chili paste (sriracha) instead.',
        '- USDA FoodData Central "Foundation Foods" (2026-10) was checked; its CSV release lacks the per-food nutrient table, so SR',
        '  Legacy is used for every single food.',
        '',
        '## Dietary Reference Intakes — `dri.json`',
        '',
        'Adult values (19–30, 31–50, 51–70, 71+; non-pregnant, non-lactating) from the National Academies DRI reports as',
        'summarised in the NIH Office of Dietary Supplements (ODS) Health Professional Fact Sheets (https://ods.od.nih.gov/factsheets/list-all/).',
        'Values are public information; the app cites them per nutrient:',
        '',
        '| Nutrient key | Kind | Source |',
        '|---|---|---|',
    ]
    for k, v in dri['nutrients'].items():
        lines.append('| `%s` | %s | %s |' % (k, v['kind'].upper(), v['source']))
    lines += [
        '',
        'Notes: the magnesium UL (350 mg) applies to supplemental magnesium only; vitamin A UL applies to preformed retinol;',
        'vitamin E, niacin and folic-acid ULs apply to supplements/fortificants. Sodium uses the CDRR (2,300 mg) as a limit.',
        '',
    ]
    with open(OUT_SOURCES, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))


if __name__ == '__main__':
    if '--resolve' in sys.argv:
        resolve(ensure_dataset(SR_NAME, SR_URL))
    else:
        build()
