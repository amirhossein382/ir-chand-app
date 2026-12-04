import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppTheme {
  static Color lightSecondryTextColor = Colors.black45;
  static Color darkSecondryTextColor = Colors.white70;
}

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  void toggleTheme() {
    emit(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }

  void setLightTheme() {
    emit(ThemeMode.light);
  }

  void setDarkTheme() {
    emit(ThemeMode.dark);
  }

  Color get secondryTextColor {
    return state == ThemeMode.dark
        ? AppTheme.darkSecondryTextColor
        : AppTheme.lightSecondryTextColor;
  }
}
