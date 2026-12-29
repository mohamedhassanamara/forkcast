import 'package:material_ui/material_ui.dart';

/// Spacing scale: 4, 8, 12, 16, 20, 24, 32, 40.
abstract final class Space {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x10 = 40;
  static const double x14 = 56;
  static const double x12 = 48;
  static const double x20 = 80;

  /// Horizontal screen padding.
  static const double screen = x5;

  /// Minimum touch target.
  static const double touch = 44;
}

/// Ready-made insets, so screens never write raw numbers.
abstract final class Insets {
  static const screen = EdgeInsets.symmetric(horizontal: Space.screen);
  static const screenList = EdgeInsets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x10);
  static const card = EdgeInsets.all(Space.x4);
  static const cardLoose = EdgeInsets.all(Space.x5);
  static const row = EdgeInsets.symmetric(horizontal: Space.x4, vertical: Space.x3);
  static const chip = EdgeInsets.symmetric(horizontal: Space.x3, vertical: Space.x1 + 2);
  static const sheet = EdgeInsets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x6);
  static const none = EdgeInsets.zero;

  static EdgeInsets all(double v) => EdgeInsets.all(v);
  static EdgeInsets h(double v) => EdgeInsets.symmetric(horizontal: v);
  static EdgeInsets v(double v) => EdgeInsets.symmetric(vertical: v);
  static EdgeInsets hv(double h, double v) => EdgeInsets.symmetric(horizontal: h, vertical: v);
  static EdgeInsets fromLTRB(double l, double t, double r, double b) => EdgeInsets.fromLTRB(l, t, r, b);
  static EdgeInsets only({double l = 0, double t = 0, double r = 0, double b = 0}) => EdgeInsets.fromLTRB(l, t, r, b);
}

/// Vertical / horizontal gaps.
abstract final class Gap {
  static const v4 = SizedBox(height: Space.x1);
  static const v8 = SizedBox(height: Space.x2);
  static const v12 = SizedBox(height: Space.x3);
  static const v16 = SizedBox(height: Space.x4);
  static const v20 = SizedBox(height: Space.x5);
  static const v24 = SizedBox(height: Space.x6);
  static const v32 = SizedBox(height: Space.x8);
  static const v40 = SizedBox(height: Space.x10);
  static const h4 = SizedBox(width: Space.x1);
  static const h8 = SizedBox(width: Space.x2);
  static const h12 = SizedBox(width: Space.x3);
  static const h16 = SizedBox(width: Space.x4);
  static const h20 = SizedBox(width: Space.x5);
}

/// Radii: 14 chips/inputs, 24 trays, 32 sheets, full pills.
abstract final class Radii {
  static const sheetTop = BorderRadius.vertical(top: Radius.circular(sheet));
  static const double chip = 14;
  static const double card = 24;
  static const double sheet = 32;
  static const double pill = 999;

  static const chipR = BorderRadius.all(Radius.circular(chip));
  static const cardR = BorderRadius.all(Radius.circular(card));
  static const sheetR = BorderRadius.vertical(top: Radius.circular(sheet));
  static const pillR = BorderRadius.all(Radius.circular(pill));
  static BorderRadius circular(double r) => BorderRadius.all(Radius.circular(r));
}

/// Hairlines and the single soft shadow token.
abstract final class Elevation {
  static const double hairline = 1;

  /// Light mode only; dark mode shows depth with surfaces.
  static List<BoxShadow> soft(Color shadow) => shadow.a == 0 ? const [] : [BoxShadow(color: shadow, blurRadius: 16, offset: const Offset(0, 4))];
}

/// Fixed component sizes.
abstract final class Sizes {
  static const double icon = 22;
  static const double iconSmall = 16;
  static const double iconLarge = 28;
  static const double button = 56;
  static const double buttonSmall = 38;
  static const double ring = 232;
  static const double plate = 300;

  /// The largest share of the screen height the plate may take.
  static const double plateOfHeight = .25;
  static const double fig = 84;
  static const double badge = 96;
  static const double bar = 8;
  static const double barThick = 14;
  static const double tabBar = 62;
}
