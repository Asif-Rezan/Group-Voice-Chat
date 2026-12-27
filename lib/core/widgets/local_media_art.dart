import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class LocalMediaArt extends StatefulWidget {
  const LocalMediaArt(
    this.value, {
    this.fontSize = 48,
    this.fit = BoxFit.cover,
    super.key,
  });
  final String value;
  final double fontSize;
  final BoxFit fit;
  @override
  State<LocalMediaArt> createState() => _LocalMediaArtState();
}

class _LocalMediaArtState extends State<LocalMediaArt> {
  Uint8List? bytes;
  @override
  void initState() {
    super.initState();
    decode();
  }

  @override
  void didUpdateWidget(LocalMediaArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) decode();
  }

  void decode() {
    bytes = null;
    if (widget.value.startsWith('data:image/')) {
      try {
        bytes = base64Decode(widget.value.split(',').last);
      } on FormatException {
        bytes = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      (widget.value.startsWith('https://') ||
          widget.value.startsWith('http://'))
      ? Image.network(
          widget.value,
          fit: widget.fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.broken_image_outlined)),
        )
      : bytes == null
      ? Center(
          child: Text(
            widget.value.startsWith('data:') ? '🖼️' : widget.value,
            style: TextStyle(fontSize: widget.fontSize),
          ),
        )
      : Image.memory(
          bytes!,
          fit: widget.fit,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.broken_image_outlined)),
        );
}
