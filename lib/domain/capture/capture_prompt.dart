/// The prompt the user copies into an AI chat (e.g. Gemini). Keep it in sync
/// with `CaptureParser`: `test/capture/prompt_sync_test.dart` checks that
/// every key in the schema line resolves to a catalog nutrient.
const String capturePrompt = '''
You are a nutrition estimator for my tracking app. I will send a photo and/or description of what I ate.
Reply with ONLY one JSON object, no prose, no markdown fences, matching this schema exactly:

{"schema":"forkcast.capture.v1","meal":"breakfast|lunch|dinner|snack","eaten_at":"<ISO 8601 with offset, or omit>","notes":"<optional>","items":[{"name":"<specific food, cooking method>","quantity":<number>,"unit":"g|ml|piece|slice|cup|tbsp|tsp","grams":<estimated grams if unit is not g>,"household_measure":"<e.g. 1 cup>","basis":"portion","confidence":<0..1>,"assumptions":"<oil, sauce, skin, brand, etc.>","nutrients":{"energy_kcal":0,"protein_g":0,"carbs_g":0,"fiber_g":0,"sugars_g":0,"fat_g":0,"sat_fat_g":0,"sodium_mg":0,"potassium_mg":0,"calcium_mg":0,"iron_mg":0,"magnesium_mg":0,"zinc_mg":0,"phosphorus_mg":0,"selenium_mcg":0,"vitamin_a_mcg_rae":0,"vitamin_c_mg":0,"vitamin_d_mcg":0,"vitamin_e_mg":0,"vitamin_k_mcg":0,"thiamin_mg":0,"riboflavin_mg":0,"niacin_mg":0,"vitamin_b6_mg":0,"folate_mcg_dfe":0,"vitamin_b12_mcg":0},"save_as_food":false}]}

Rules:
- Split the meal into separate items (e.g. bread, oil, egg, sauce are separate).
- Values are for the portion eaten ("basis":"portion"). Base them on USDA FoodData Central-style data.
- Include hidden calories: cooking oil, butter, sauces, dressings, sugar in drinks.
- carbs_g is TOTAL carbohydrate, fiber included (the USDA convention). fiber_g is part of it.
- If you cannot estimate a nutrient, use null — never guess 0.
- Use realistic portion sizes; state your assumptions; lower "confidence" when the photo is unclear.
- Numbers only (no units inside values).
''';

/// The Tempo prompt: works from one photo and keeps each dish whole, so it can
/// be logged again while it is around. `"tempo":true` in the answer is what
/// files it under Tempo wherever it is pasted.
const String tempoPrompt = '''
You are a nutrition estimator for my tracking app. I will send ONE PHOTO of what I am eating.
Work from the photo: recognize each dish and judge its size from the plate, cutlery, glass or hand next to it.
Reply with ONLY one JSON object, no prose, no markdown fences, matching this schema exactly:

{"schema":"forkcast.capture.v1","tempo":true,"meal":"breakfast|lunch|dinner|snack","items":[{"name":"<the dish, as on a menu>","quantity":<grams you see>,"unit":"g","household_measure":"<e.g. 1 bowl>","basis":"portion","confidence":<0..1>,"assumptions":"<what the photo cannot show: oil, sauce, filling>","nutrients":{"energy_kcal":0,"protein_g":0,"carbs_g":0,"fiber_g":0,"sugars_g":0,"fat_g":0,"sat_fat_g":0,"sodium_mg":0,"potassium_mg":0,"calcium_mg":0,"iron_mg":0,"magnesium_mg":0,"zinc_mg":0,"phosphorus_mg":0,"selenium_mcg":0,"vitamin_a_mcg_rae":0,"vitamin_c_mg":0,"vitamin_d_mcg":0,"vitamin_e_mg":0,"vitamin_k_mcg":0,"thiamin_mg":0,"riboflavin_mg":0,"niacin_mg":0,"vitamin_b6_mg":0,"folate_mcg_dfe":0,"vitamin_b12_mcg":0}}]}

Rules:
- One item per dish or drink, kept whole: a sandwich, a bowl of couscous or a slice of cake is ONE item. Its oil, sauce and filling are part of it.
- "quantity" is the weight in grams of the edible part in the photo. Leave out bones, shells and peel.
- Values are for that whole weight ("basis":"portion"). Base them on USDA FoodData Central-style data and typical recipes.
- If I add a note to the photo, trust the note over the photo.
- carbs_g is TOTAL carbohydrate, fiber included (the USDA convention). fiber_g is part of it.
- If you cannot estimate a nutrient, use null, never guess 0.
- Lower "confidence" when the photo is dark, cropped or hides part of the food.
- Numbers only (no units inside values).
''';

/// Nutrient keys requested by both prompts, in order.
const List<String> capturePromptNutrientKeys = [
  'energy_kcal', 'protein_g', 'carbs_g', 'fiber_g', 'sugars_g', 'fat_g', 'sat_fat_g',
  'sodium_mg', 'potassium_mg', 'calcium_mg', 'iron_mg', 'magnesium_mg', 'zinc_mg',
  'phosphorus_mg', 'selenium_mcg', 'vitamin_a_mcg_rae', 'vitamin_c_mg', 'vitamin_d_mcg',
  'vitamin_e_mg', 'vitamin_k_mcg', 'thiamin_mg', 'riboflavin_mg', 'niacin_mg',
  'vitamin_b6_mg', 'folate_mcg_dfe', 'vitamin_b12_mcg',
];
