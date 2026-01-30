import 'package:flutter/material.dart';
import '../../flavors/flavors_config.dart';

class AppColors {
  static const Color primary = Color(0xff102A4E);
  static const Color text = Color(0xff677381);
  static const Color skyBlue = Color(0xFF4DA3FF);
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
  static const darkBackground = Color(0xFF174368);
  static const darkCard = Color(0xFF1F4E75);
  static const iconsDark = Color(0xFFE6F1F8);
static const textFieldDark = Color(0xFF1B3F5E);

  static Color scaffoldBackgroundColor = FlavorConfig.instance.color;
}
