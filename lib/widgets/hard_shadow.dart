import 'package:flutter/material.dart';

class HardShadow extends StatelessWidget {
  final double radius;
  final Widget child;

  const HardShadow({super.key, required this.radius, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(2, 2)),
        ],
      ),
      child: child,
    );
  }
}
