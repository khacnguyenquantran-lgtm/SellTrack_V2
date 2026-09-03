import 'package:flutter/material.dart';

/// DashboardCard
///
/// Base card used throughout SellTrack.
///
/// Rules:
/// - Radius: 16
/// - Padding: 16
/// - Elevation: 2
/// - No business logic
/// - Reusable

class DashboardCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double elevation;
  final BorderRadiusGeometry borderRadius;

  const DashboardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.elevation = 2,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(16),
    ),
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation,
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}