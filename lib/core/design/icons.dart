import 'package:material_ui/material_ui.dart';

/// The app's one icon set: Phosphor (MIT, fonts bundled in assets/fonts).
/// Screens use these names only, never `Icons.*`.
abstract final class FcIcons {
  // Tabs (regular / filled for the selected state).
  static const today = IconData(0xe5b6, fontFamily: 'PhosphorRegular');
  static const todayOn = IconData(0xe5b6, fontFamily: 'PhosphorFill');
  static const log = IconData(0xe30c, fontFamily: 'PhosphorRegular');
  static const logOn = IconData(0xe30c, fontFamily: 'PhosphorBold');
  static const progress = IconData(0xe154, fontFamily: 'PhosphorRegular');
  static const progressOn = IconData(0xe154, fontFamily: 'PhosphorBold');
  static const game = IconData(0xe67e, fontFamily: 'PhosphorRegular');
  static const gameOn = IconData(0xe67e, fontFamily: 'PhosphorFill');
  static const settings = IconData(0xe272, fontFamily: 'PhosphorRegular');
  static const settingsOn = IconData(0xe272, fontFamily: 'PhosphorFill');

  // Actions.
  static const camera = IconData(0xe10e, fontFamily: 'PhosphorRegular');
  static const paste = IconData(0xe198, fontFamily: 'PhosphorRegular');
  static const add = IconData(0xe3d4, fontFamily: 'PhosphorRegular');
  static const addBold = IconData(0xe3d4, fontFamily: 'PhosphorBold');
  static const remove = IconData(0xe32a, fontFamily: 'PhosphorRegular');
  static const check = IconData(0xe182, fontFamily: 'PhosphorBold');
  static const close = IconData(0xe4f6, fontFamily: 'PhosphorRegular');
  static const chevron = IconData(0xe13a, fontFamily: 'PhosphorRegular');
  static const back = IconData(0xe138, fontFamily: 'PhosphorRegular');
  static const down = IconData(0xe136, fontFamily: 'PhosphorRegular');
  static const more = IconData(0xe1fe, fontFamily: 'PhosphorRegular');
  static const edit = IconData(0xe3b4, fontFamily: 'PhosphorRegular');
  static const delete = IconData(0xe4a6, fontFamily: 'PhosphorRegular');
  static const copy = IconData(0xe1ca, fontFamily: 'PhosphorRegular');
  static const share = IconData(0xeaf0, fontFamily: 'PhosphorRegular');
  static const download = IconData(0xe20c, fontFamily: 'PhosphorRegular');
  static const refresh = IconData(0xe094, fontFamily: 'PhosphorRegular');
  static const undo = IconData(0xe038, fontFamily: 'PhosphorRegular');
  static const search = IconData(0xe30c, fontFamily: 'PhosphorRegular');
  static const quickAdd = IconData(0xe2de, fontFamily: 'PhosphorRegular');
  static const template = IconData(0xe0ea, fontFamily: 'PhosphorRegular');
  static const logTemplate = IconData(0xe2f8, fontFamily: 'PhosphorRegular');
  static const info = IconData(0xe2ce, fontFamily: 'PhosphorRegular');
  static const code = IconData(0xe1bc, fontFamily: 'PhosphorRegular');

  // Domain.
  static const kcal = IconData(0xe624, fontFamily: 'PhosphorFill');
  static const flame = IconData(0xe624, fontFamily: 'PhosphorRegular');
  static const streak = IconData(0xe242, fontFamily: 'PhosphorFill');
  static const protein = IconData(0xe812, fontFamily: 'PhosphorRegular');
  static const fiber = IconData(0xe2da, fontFamily: 'PhosphorRegular');
  static const meal = IconData(0xe262, fontFamily: 'PhosphorRegular');
  static const walk = IconData(0xe73a, fontFamily: 'PhosphorRegular');
  static const steps = IconData(0xea88, fontFamily: 'PhosphorRegular');
  static const workout = IconData(0xe0b6, fontFamily: 'PhosphorRegular');
  static const timer = IconData(0xe492, fontFamily: 'PhosphorRegular');
  static const target = IconData(0xe47c, fontFamily: 'PhosphorRegular');
  static const quest = IconData(0xe244, fontFamily: 'PhosphorRegular');
  static const shield = IconData(0xe40a, fontFamily: 'PhosphorFill');
  static const verified = IconData(0xe606, fontFamily: 'PhosphorFill');
  static const ai = IconData(0xe6a2, fontFamily: 'PhosphorFill');
  static const sparkle = IconData(0xe6a2, fontFamily: 'PhosphorRegular');
  static const custom = IconData(0xe4c2, fontFamily: 'PhosphorRegular');
  static const person = IconData(0xe4c2, fontFamily: 'PhosphorRegular');
  static const recipe = IconData(0xe764, fontFamily: 'PhosphorRegular');
  static const book = IconData(0xe0e6, fontFamily: 'PhosphorRegular');
  static const health = IconData(0xe2a8, fontFamily: 'PhosphorFill');
  static const heart = IconData(0xe2a8, fontFamily: 'PhosphorRegular');
  static const heartbeat = IconData(0xe2ac, fontFamily: 'PhosphorRegular');
  static const bell = IconData(0xe0ce, fontFamily: 'PhosphorRegular');
  static const scale = IconData(0xe750, fontFamily: 'PhosphorRegular');
  static const warning = IconData(0xe4e0, fontFamily: 'PhosphorFill');
  static const moon = IconData(0xe330, fontFamily: 'PhosphorRegular');
  static const rest = IconData(0xe0cc, fontFamily: 'PhosphorRegular');
  static const calendar = IconData(0xe108, fontFamily: 'PhosphorRegular');
  static const crown = IconData(0xe614, fontFamily: 'PhosphorFill');
  static const medal = IconData(0xe320, fontFamily: 'PhosphorRegular');
  static const lock = IconData(0xe2fa, fontFamily: 'PhosphorRegular');
  static const up = IconData(0xe08e, fontFamily: 'PhosphorBold');
  static const chart = IconData(0xe150, fontFamily: 'PhosphorRegular');
  static const star = IconData(0xe46a, fontFamily: 'PhosphorFill');
  static const boss = IconData(0xe7ae, fontFamily: 'PhosphorRegular');
  static const sword = IconData(0xe5ba, fontFamily: 'PhosphorRegular');
  static const xp = IconData(0xe2de, fontFamily: 'PhosphorFill');
  static const pantry = IconData(0xe7e0, fontFamily: 'PhosphorRegular');
  static const pantryOn = IconData(0xe7e0, fontFamily: 'PhosphorFill');
  static const coin = IconData(0xe60e, fontFamily: 'PhosphorFill');
  static const shop = IconData(0xe470, fontFamily: 'PhosphorRegular');
  static const sound = IconData(0xe44a, fontFamily: 'PhosphorRegular');
  static const carrot = IconData(0xed38, fontFamily: 'PhosphorRegular');
  static const appearance = IconData(0xe18c, fontFamily: 'PhosphorRegular');
  static const text = IconData(0xe6ee, fontFamily: 'PhosphorRegular');
  static const sliders = IconData(0xe434, fontFamily: 'PhosphorRegular');
  static const robot = IconData(0xe762, fontFamily: 'PhosphorRegular');
  static const apple = IconData(0xe516, fontFamily: 'PhosphorRegular');
  static const clipboard = IconData(0xe196, fontFamily: 'PhosphorRegular');
  static const sun = IconData(0xe472, fontFamily: 'PhosphorRegular');
  static const pill = IconData(0xe700, fontFamily: 'PhosphorRegular');
  static const drop = IconData(0xe210, fontFamily: 'PhosphorRegular');
  static const dropOn = IconData(0xe210, fontFamily: 'PhosphorFill');
  static const sneaker = IconData(0xe80c, fontFamily: 'PhosphorRegular');
  static const draw = IconData(0xe21c, fontFamily: 'PhosphorBold');
  static const loss = IconData(0xe03e, fontFamily: 'PhosphorBold');
  static const win = IconData(0xe08e, fontFamily: 'PhosphorBold');
  static const underFueled = meal;
  static const live = IconData(0xe18a, fontFamily: 'PhosphorFill');
}

/// Icon sized and coloured from the design system.
class FcIcon extends StatelessWidget {
  const FcIcon(this.icon, {super.key, this.size, this.color, this.semanticLabel});
  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
}
