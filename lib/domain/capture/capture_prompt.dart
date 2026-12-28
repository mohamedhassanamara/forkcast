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

/// Nutrient keys requested by [capturePrompt], in order.
const List<String> capturePromptNutrientKeys = [
  'energy_kcal', 'protein_g', 'carbs_g', 'fiber_g', 'sugars_g', 'fat_g', 'sat_fat_g',
  'sodium_mg', 'potassium_mg', 'calcium_mg', 'iron_mg', 'magnesium_mg', 'zinc_mg',
  'phosphorus_mg', 'selenium_mcg', 'vitamin_a_mcg_rae', 'vitamin_c_mg', 'vitamin_d_mcg',
  'vitamin_e_mg', 'vitamin_k_mcg', 'thiamin_mg', 'riboflavin_mg', 'niacin_mg',
  'vitamin_b6_mg', 'folate_mcg_dfe', 'vitamin_b12_mcg',
];
