import 'package:flutter/material.dart';

/// Responsive breakpoints for the desktop app
class Breakpoints {
  Breakpoints._();

  /// Compact layout: single column, collapsed sidebar
  static const double compact = 900;

  /// Medium layout: sidebar + main content
  static const double medium = 1200;

  /// Expanded layout: sidebar + main + log panel
  static const double expanded = 1500;

  /// Sidebar width
  static const double sidebarWidth = 280;
  static const double sidebarCollapsedWidth = 72;

  /// Log panel width
  static const double logPanelWidth = 380;
  static const double logPanelMinWidth = 300;
  static const double logPanelMaxWidth = 500;

  /// Minimum window size
  static const double minWindowWidth = 1000;
  static const double minWindowHeight = 700;
}

/// Layout type based on screen width
enum LayoutType {
  compact,
  medium,
  expanded,
}

/// Get layout type from screen width
LayoutType getLayoutType(double width) {
  if (width < Breakpoints.compact) {
    return LayoutType.compact;
  } else if (width < Breakpoints.medium) {
    return LayoutType.medium;
  } else {
    return LayoutType.expanded;
  }
}

/// Responsive builder widget that rebuilds on layout changes
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, LayoutType layoutType, BoxConstraints constraints) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layoutType = getLayoutType(constraints.maxWidth);
        return builder(context, layoutType, constraints);
      },
    );
  }
}

/// Extension methods for BuildContext
extension ResponsiveContext on BuildContext {
  /// Get current screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get current screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Get current layout type
  LayoutType get layoutType => getLayoutType(screenWidth);

  /// Check if layout is compact
  bool get isCompact => layoutType == LayoutType.compact;

  /// Check if layout is medium
  bool get isMedium => layoutType == LayoutType.medium;

  /// Check if layout is expanded
  bool get isExpanded => layoutType == LayoutType.expanded;

  /// Check if sidebar should be collapsed
  bool get shouldCollapseSidebar => isCompact;

  /// Check if log panel should be hidden by default
  bool get shouldHideLogPanel => isCompact || isMedium;

  /// Get sidebar width based on layout
  double get sidebarWidth {
    if (shouldCollapseSidebar) {
      return Breakpoints.sidebarCollapsedWidth;
    }
    return Breakpoints.sidebarWidth;
  }

  /// Get main content width
  double get mainContentWidth {
    final total = screenWidth;
    final sidebar = sidebarWidth;
    final logPanel = shouldHideLogPanel ? 0.0 : Breakpoints.logPanelWidth;
    return total - sidebar - logPanel;
  }
}

/// Responsive value selector
class ResponsiveValue<T> {
  final T compact;
  final T? medium;
  final T? expanded;

  const ResponsiveValue({
    required this.compact,
    this.medium,
    this.expanded,
  });

  /// Get value for the given layout type
  T get(LayoutType layoutType) {
    switch (layoutType) {
      case LayoutType.compact:
        return compact;
      case LayoutType.medium:
        return medium ?? compact;
      case LayoutType.expanded:
        return expanded ?? medium ?? compact;
    }
  }

  /// Get value for the given context
  T of(BuildContext context) {
    return get(context.layoutType);
  }
}

/// Responsive padding values
class ResponsivePadding {
  ResponsivePadding._();

  static const ResponsiveValue<EdgeInsets> page = ResponsiveValue(
    compact: EdgeInsets.all(16),
    medium: EdgeInsets.all(24),
    expanded: EdgeInsets.all(32),
  );

  static const ResponsiveValue<EdgeInsets> card = ResponsiveValue(
    compact: EdgeInsets.all(12),
    medium: EdgeInsets.all(16),
    expanded: EdgeInsets.all(20),
  );

  static const ResponsiveValue<EdgeInsets> listItem = ResponsiveValue(
    compact: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    medium: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    expanded: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  );
}

/// Responsive spacing values
class ResponsiveSpacing {
  ResponsiveSpacing._();

  static const ResponsiveValue<double> small = ResponsiveValue(
    compact: 8,
    medium: 12,
    expanded: 16,
  );

  static const ResponsiveValue<double> medium = ResponsiveValue(
    compact: 16,
    medium: 20,
    expanded: 24,
  );

  static const ResponsiveValue<double> large = ResponsiveValue(
    compact: 24,
    medium: 32,
    expanded: 40,
  );
}

/// Responsive font sizes
class ResponsiveFontSize {
  ResponsiveFontSize._();

  static const ResponsiveValue<double> title = ResponsiveValue(
    compact: 20,
    medium: 24,
    expanded: 28,
  );

  static const ResponsiveValue<double> subtitle = ResponsiveValue(
    compact: 16,
    medium: 18,
    expanded: 20,
  );

  static const ResponsiveValue<double> body = ResponsiveValue(
    compact: 13,
    medium: 14,
    expanded: 15,
  );

  static const ResponsiveValue<double> caption = ResponsiveValue(
    compact: 11,
    medium: 12,
    expanded: 13,
  );
}

/// Animated responsive container
class AnimatedResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Duration duration;
  final Curve curve;

  const AnimatedResponsiveContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      curve: curve,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      child: child,
    );
  }
}

