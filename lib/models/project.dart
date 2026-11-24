import 'package:flutter/material.dart';
import 'base_model.dart';

class Project {
  int id;
  String name;
  Color? color;

  Project({
    required this.id,
    required this.name,
    this.color,
  });

  // Helper to generate a simple ID
  static int generateId() => DateTime.now().millisecondsSinceEpoch.remainder(100000);
}
