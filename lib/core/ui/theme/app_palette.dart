import 'package:material_ui/material_ui.dart';

/// Raw colors from Figma. Screens never use these directly, only through
/// the AppColors tokens: a token has a value in each theme, a palette color
/// does not.
abstract final class AppPalette {
  static const white = Color(0xFFFFFFFF);

  static const cream50 = Color(0xFFFFF7EE);
  static const cream100 = Color(0xFFF3EFEA);
  static const cream200 = Color(0xFFEFE6DA);

  static const ink400 = Color(0xFF8E8AA3);
  static const ink500 = Color(0xFF6B6880);
  static const ink900 = Color(0xFF1D1A2B);

  static const coral500 = Color(0xFFFF6B4A);
  static const orange500 = Color(0xFFFF7A45);
  static const yellow500 = Color(0xFFFFCF3F);
  static const teal500 = Color(0xFF2EC4B6);
  static const teal100 = Color(0xFFBFEDE6);
  static const violet500 = Color(0xFF7B61FF);
  static const violet100 = Color(0xFFCFC5FF);
  static const red100 = Color(0xFFFFF1F3);
  static const red500 = Color(0xFFE43B4F);

  static const orange200 = Color(0xFFFFC9B0);
  static const orange300 = Color(0xFFFF9A6E);
  static const orange50 = Color(0xFFFFF1E8);
  static const pink500 = Color(0xFFFF4F7B);
  static const teal150 = Color(0xFFAEE6DD);
  static const teal300 = Color(0xFF7FDCD3);
  static const teal50 = Color(0xFFE8F8F6);
  static const violet300 = Color(0xFFA08CFF);
  static const violet50 = Color(0xFFF1EDFF);
  static const yellow50 = Color(0xFFFFF6D6);

  static const peach100 = Color(0xFFFFD9C2);
  static const peach200 = Color(0xFFFFCBAE);
  static const wood300 = Color(0xFFF3B98C);
  static const wood350 = Color(0xFFEDA877);
  static const wood400 = Color(0xFFDD9C6C);
  static const wood500 = Color(0xFFD48D5B);
  static const night500 = Color(0xFF534A82);
  static const night600 = Color(0xFF4A4275);
  static const plum400 = Color(0xFF8A6A8C);
  static const plum500 = Color(0xFF735577);
}
