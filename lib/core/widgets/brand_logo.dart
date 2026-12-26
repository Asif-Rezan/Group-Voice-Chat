import 'package:flutter/material.dart';

/// Shared project-generated emblem used by login and application branding.
class BrandLogo extends StatelessWidget {
  const BrandLogo({this.size = 112, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'YoSo voice chat logo',
    image: true,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size * .24),
      child: Image.asset(
        'assets/images/app_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    ),
  );
}
