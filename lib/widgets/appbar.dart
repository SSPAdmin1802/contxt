import 'package:flutter/material.dart';

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Color> colors;
  final List<Widget>? actions; // Add actions parameter

  const GradientAppBar({
    super.key,
    required this.title,
    required this.colors,
    this.actions, // Make actions optional
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: AppBar(
        title: title,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: actions, // Use the provided actions
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
