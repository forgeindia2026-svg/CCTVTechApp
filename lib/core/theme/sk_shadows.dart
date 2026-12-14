import 'package:flutter/material.dart';

abstract class SkShadows {
  static const BoxShadow sm = BoxShadow(
    color: Color(0x0F0F172A),
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  static const BoxShadow md = BoxShadow(
    color: Color(0x1A0F172A),
    blurRadius: 10,
    offset: Offset(0, 4),
  );

  static const BoxShadow lg = BoxShadow(
    color: Color(0x1F0F172A),
    blurRadius: 20,
    offset: Offset(0, 8),
  );
}
