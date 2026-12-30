import 'package:material_ui/material_ui.dart';

/// Breakpoints tailored for Android phones, foldables, and tablets.
class ResponsiveBreakpoints {
  static const double compactPhone = 360;
  static const double tablet = 650;
  static const double wideTablet = 900;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactPhone;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet;

  static bool isWideTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideTablet;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= wideTablet) return 32;
    if (width >= tablet) return 24;
    if (width < compactPhone) return 12;
    return 16;
  }

  static double maxContentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= wideTablet) return 960;
    if (width >= tablet) return 760;
    return double.infinity;
  }
}

/// Centers and constrains page content so screens look crisp on compact
/// phones, large phones, foldables, and tablets alike.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        EdgeInsets.symmetric(
          horizontal: ResponsiveBreakpoints.horizontalPadding(context),
        );
    final effectiveMaxWidth =
        maxWidth ?? ResponsiveBreakpoints.maxContentWidth(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        child: Padding(
          padding: effectivePadding,
          child: child,
        ),
      ),
    );
  }
}

/// Convenience wrapper for scrollable screens using [ResponsiveContainer]
/// inside a [SafeArea].
class ResponsiveScrollView extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  const ResponsiveScrollView({
    super.key,
    required this.children,
    this.padding,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final hPad = ResponsiveBreakpoints.horizontalPadding(context);
    final effectiveMaxWidth =
        maxWidth ?? ResponsiveBreakpoints.maxContentWidth(context);

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
          child: ListView(
            padding: padding ?? EdgeInsets.fromLTRB(hPad, 8, hPad, 32),
            children: children,
          ),
        ),
      ),
    );
  }
}
