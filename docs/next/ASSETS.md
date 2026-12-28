# Assets and licences

| Asset | Where | Origin and licence |
|---|---|---|
| Fig, foods, jars, medals, plate, dome, boss, widgets' plate | `lib/core/design/art/`, `ios/ForkcastWidgets/` | Original, drawn in code for this app |
| App icon, launch image, share image | `ios/Runner/Assets.xcassets`, `website/src/assets/art` | Rendered from that same code by `test/screenshots/brand_art_test.dart` |
| Sounds | written by `tool/make_sounds.py` | Original, synthesised; no samples |
| Icons | `assets/fonts/Phosphor-*.ttf` | Phosphor Icons, MIT (`assets/fonts/Phosphor-LICENSE.txt`) |
| Lettering | system font (SF Pro Rounded) | Comes with iOS; not bundled |
| Food data | `assets/db/foods.json` | USDA FoodData Central SR Legacy, CC0 1.0 |
| Reference intakes | `assets/db/dri.json` | National Academies DRI values via NIH ODS; public information |
| Website screenshots and recordings | `website/src/assets/` | Taken from this app with demo data |

`assets/icon/*.svg` and `tool/render_icons.py` are the **old** icon. Nothing uses them.
