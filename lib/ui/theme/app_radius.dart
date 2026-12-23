import 'package:flutter/material.dart';

abstract class AppRadius {
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r28 = 28;
  static const double full = 999;

  static BorderRadius get input => BorderRadius.circular(r12);
  static BorderRadius get button => BorderRadius.circular(r16);
  static BorderRadius get chip => BorderRadius.circular(r20);
  static BorderRadius get card => BorderRadius.circular(r24);
  static BorderRadius get hero => BorderRadius.circular(r28);
  static BorderRadius get pill => BorderRadius.circular(full);
}
