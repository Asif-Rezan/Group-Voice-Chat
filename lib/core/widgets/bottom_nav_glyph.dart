import 'package:flutter/material.dart';
import 'reference_art.dart';

class BottomNavGlyph extends StatelessWidget {
  const BottomNavGlyph({
    required this.index,
    required this.selected,
    super.key,
  });
  final int index;
  final bool selected;
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      ReferenceArt(
        'main_tab_${['home', 'moment', 'message', 'mine'][index]}_${selected ? 'selected' : 'unselected'}_icon.png',
        width: 30,
        height: 30,
      ),
      if (index == 2)
        const Positioned(
          top: 0,
          right: -1,
          child: CircleAvatar(radius: 4, backgroundColor: Color(0xFFEB5156)),
        ),
    ],
  );
}
