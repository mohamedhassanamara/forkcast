/// The reply an AI chat might give for a Tunisian lunch photo, used by the
/// "Capture with AI" tour. Two warnings on purpose: the couscous energy does
/// not match its macros (Atwater), and the bread is low-confidence. Olive oil
/// matches a verified food, so the review offers "Use verified values?".
const tourSampleCapture = '''
{"schema":"forkcast.capture.v1","meal":"lunch","notes":"Tunisian lunch, home style","items":[
 {"name":"Couscous with chicken and vegetables","quantity":420,"unit":"g","household_measure":"1 deep plate","basis":"portion","confidence":0.75,
  "assumptions":"chicken thigh with skin, carrot, zucchini, chickpeas, harissa broth",
  "nutrients":{"energy_kcal":520,"protein_g":38,"carbs_g":82,"fiber_g":8,"fat_g":22,"sat_fat_g":5,"sodium_mg":980,"potassium_mg":760,"iron_mg":3.1,"magnesium_mg":88,"vitamin_a_mcg_rae":410,"vitamin_c_mg":14}},
 {"name":"Tabouna bread","quantity":90,"unit":"g","household_measure":"a quarter loaf","basis":"portion","confidence":0.35,
  "assumptions":"traditional clay-oven bread, size hard to judge from the photo",
  "nutrients":{"energy_kcal":245,"protein_g":8,"carbs_g":48,"fiber_g":2.5,"fat_g":2,"sodium_mg":430}},
 {"name":"Olive oil","quantity":10,"unit":"g","household_measure":"2 tsp drizzled","basis":"portion","confidence":0.6,
  "nutrients":{"energy_kcal":88,"fat_g":10,"sat_fat_g":1.4,"vitamin_e_mg":1.4,"vitamin_k_mcg":6}}
]}
''';
