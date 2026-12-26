import 'package:flutter/material.dart';

/// Decorative image resources from the locally supplied reference application.
class ReferenceArt extends StatelessWidget {
  const ReferenceArt(
    this.file, {
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    super.key,
  });
  final String file;
  final double? width, height;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/reference/$file',
    width: width,
    height: height,
    fit: fit,
    excludeFromSemantics: true,
  );
}
