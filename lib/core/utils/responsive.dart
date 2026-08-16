import 'dart:math';
import 'package:flutter/material.dart';

/// Screen device category based on logical screen width.
enum DeviceScreenType {
  compactMobile, // < 360dp width (e.g. small budget Androids, older compact iPhones)
  standardMobile, // 360dp - 440dp width (e.g. Oppo F27, Oppo A series, Vivo V/Y series, POCO X/M series, iPhone 14/15/16, Redmi, Realme)
  largeMobile, // 440dp - 600dp width (Phablets, large foldables unfolded portrait)
  tablet, // 600dp - 900dp width (iPads, Android Tablets, Foldable main screens)
  desktop, // > 900dp width (Windows Desktop, Surface, Large tablets landscape)
}

class Responsive {
  Responsive._();

  /// Determine current device screen category.
  static DeviceScreenType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return DeviceScreenType.compactMobile;
    if (width < 440) return DeviceScreenType.standardMobile;
    if (width < 600) return DeviceScreenType.largeMobile;
    if (width < 900) return DeviceScreenType.tablet;
    return DeviceScreenType.desktop;
  }

  /// Whether current orientation is landscape.
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Max content width constraint to prevent awkward stretch on wide screens (tablets/desktop Windows).
  static double maxContentWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 900) return 720.0;
    if (width > 600) return 580.0;
    return double.infinity;
  }

  /// Responsive dynamic horizontal padding.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 12.0;
    if (width < 440) return 20.0;
    if (width < 600) return 24.0;
    return 32.0;
  }

  /// Responsive dynamic font size scaling.
  static double adaptiveFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 340) return baseSize * 0.88;
    if (width < 380) return baseSize * 0.94;
    if (width > 600) return min(baseSize * 1.15, baseSize + 4.0);
    return baseSize;
  }
}

/// A responsive wrapper widget that centers content and applies standard
/// max content width constraints for tablets and Windows desktop.
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool enableScrollView;

  const ResponsiveBody({
    super.key,
    required this.child,
    this.padding,
    this.enableScrollView = true,
  });

  @override
  Widget build(BuildContext context) {
    final pad = padding ??
        EdgeInsets.symmetric(
          horizontal: Responsive.horizontalPadding(context),
          vertical: 16.0,
        );

    Widget content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: Responsive.maxContentWidth(context),
        ),
        child: Padding(
          padding: pad,
          child: child,
        ),
      ),
    );

    if (enableScrollView) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: content,
      );
    }

    return content;
  }
}
