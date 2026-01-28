import 'package:flutter/material.dart';
import '../../flavors/flavors_config.dart';

class AppColors {
  static const Color primary = Color(0xff1A2C4E);
  static const Color secondary = Color(0xfff7f7f7);
  static const Color text = Color(0xff677381);
  static const Color skyBlue = Color(0xff4FC3F7);
  static const Color orange = Color(0xffF9A825);
  static const Color white = Colors.white;
  static const Color textFieldBackground = Color(0xffeeeeee);
  static const Color black = Color(0xFF3D3D3D);
  static const Color success = Color(0xFF4CAF50);
  static const Color red = Color(0xFFFF3B30);
  static const Color info = Color(0xFF296CAF);
  static const Color warning = Color.fromARGB(255, 253, 217, 133);
  static const Color greyLight = Color(0xFFB3B3B3);
  static const Color greyDark = Color(0xFF787878);

  // Dark mode colors
  static const darkBackground = Color(0xFF121212);
  static const darkCard = Color(0xFF1E1E1E);
  static const iconsDark = Color(0xFFE0E0E0);
  static const Color textFieldDark = Color(0xFF1C1C1C);

  // static const textFormFieldBG = Color(0xFFF5F5F5); // keep from light
  // static const scaffoldBackgroundColor = Color(0xFFF9FAFB);
  static Color scaffoldBackgroundColor = FlavorConfig.instance.color;
}
