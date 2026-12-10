import 'package:flutter/painting.dart';

extension WarnaLembut on Color {
  Color lembut(double alpha) => withAlpha((alpha * 255).round());
}
