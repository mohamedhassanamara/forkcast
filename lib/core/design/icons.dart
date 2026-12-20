import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// The app's one icon set (Phosphor). Screens use these names only.
abstract final class FcIcons {
  // Tabs (regular / filled for the selected state).
  static const today = PhosphorIconsRegular.sunHorizon;
  static const todayOn = PhosphorIconsFill.sunHorizon;
  static const log = PhosphorIconsRegular.magnifyingGlass;
  static const logOn = PhosphorIconsBold.magnifyingGlass;
  static const progress = PhosphorIconsRegular.chartLine;
  static const progressOn = PhosphorIconsBold.chartLine;
  static const game = PhosphorIconsRegular.trophy;
  static const gameOn = PhosphorIconsFill.trophy;
  static const settings = PhosphorIconsRegular.gearSix;
  static const settingsOn = PhosphorIconsFill.gearSix;

  // Actions.
  static const paste = PhosphorIconsRegular.clipboardText;
  static const add = PhosphorIconsRegular.plus;
  static const addBold = PhosphorIconsBold.plus;
  static const remove = PhosphorIconsRegular.minus;
  static const check = PhosphorIconsBold.check;
  static const close = PhosphorIconsRegular.x;
  static const chevron = PhosphorIconsRegular.caretRight;
  static const back = PhosphorIconsRegular.caretLeft;
  static const down = PhosphorIconsRegular.caretDown;
  static const more = PhosphorIconsRegular.dotsThree;
  static const edit = PhosphorIconsRegular.pencilSimple;
  static const delete = PhosphorIconsRegular.trash;
  static const copy = PhosphorIconsRegular.copy;
  static const share = PhosphorIconsRegular.export;
  static const download = PhosphorIconsRegular.downloadSimple;
  static const refresh = PhosphorIconsRegular.arrowsClockwise;
  static const undo = PhosphorIconsRegular.arrowCounterClockwise;
  static const search = PhosphorIconsRegular.magnifyingGlass;
  static const quickAdd = PhosphorIconsRegular.lightning;
  static const template = PhosphorIconsRegular.bookmarkSimple;
  static const logTemplate = PhosphorIconsRegular.listPlus;
  static const info = PhosphorIconsRegular.info;
  static const code = PhosphorIconsRegular.code;

  // Domain.
  static const kcal = PhosphorIconsFill.flame;
  static const flame = PhosphorIconsRegular.flame;
  static const streak = PhosphorIconsFill.fire;
  static const protein = PhosphorIconsRegular.egg;
  static const fiber = PhosphorIconsRegular.leaf;
  static const meal = PhosphorIconsRegular.forkKnife;
  static const walk = PhosphorIconsRegular.personSimpleWalk;
  static const steps = PhosphorIconsRegular.footprints;
  static const workout = PhosphorIconsRegular.barbell;
  static const timer = PhosphorIconsRegular.timer;
  static const target = PhosphorIconsRegular.target;
  static const quest = PhosphorIconsRegular.flag;
  static const shield = PhosphorIconsFill.shield;
  static const verified = PhosphorIconsFill.sealCheck;
  static const ai = PhosphorIconsFill.sparkle;
  static const sparkle = PhosphorIconsRegular.sparkle;
  static const custom = PhosphorIconsRegular.user;
  static const person = PhosphorIconsRegular.user;
  static const recipe = PhosphorIconsRegular.cookingPot;
  static const book = PhosphorIconsRegular.bookOpen;
  static const health = PhosphorIconsFill.heart;
  static const heart = PhosphorIconsRegular.heart;
  static const heartbeat = PhosphorIconsRegular.heartbeat;
  static const bell = PhosphorIconsRegular.bell;
  static const scale = PhosphorIconsRegular.scales;
  static const warning = PhosphorIconsFill.warning;
  static const moon = PhosphorIconsRegular.moon;
  static const rest = PhosphorIconsRegular.bed;
  static const calendar = PhosphorIconsRegular.calendar;
  static const crown = PhosphorIconsFill.crown;
  static const medal = PhosphorIconsRegular.medal;
  static const lock = PhosphorIconsRegular.lock;
  static const up = PhosphorIconsBold.arrowUp;
  static const chart = PhosphorIconsRegular.chartBar;
  static const star = PhosphorIconsFill.star;
  static const boss = PhosphorIconsRegular.mountains;
  static const sword = PhosphorIconsRegular.sword;
  static const xp = PhosphorIconsFill.lightning;
  static const carrot = PhosphorIconsRegular.carrot;
  static const appearance = PhosphorIconsRegular.circleHalf;
  static const text = PhosphorIconsRegular.textAa;
  static const sliders = PhosphorIconsRegular.slidersHorizontal;
  static const robot = PhosphorIconsRegular.robot;
  static const apple = PhosphorIconsRegular.appleLogo;
  static const clipboard = PhosphorIconsRegular.clipboard;
  static const sun = PhosphorIconsRegular.sun;
  static const drop = PhosphorIconsRegular.drop;
  static const sneaker = PhosphorIconsRegular.sneaker;
  static const draw = PhosphorIconsBold.equals;
  static const loss = PhosphorIconsBold.arrowDown;
  static const win = PhosphorIconsBold.arrowUp;
  static const underFueled = PhosphorIconsRegular.batteryLow;
  static const live = PhosphorIconsFill.circle;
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
