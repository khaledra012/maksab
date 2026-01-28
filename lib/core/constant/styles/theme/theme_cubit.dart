import 'package:injectable/injectable.dart';
import 'package:tadween/core/constant/styles/app_light_theme.dart';
import 'package:tadween/core/constant/styles/app_dark_theme.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/service/cache_service.dart';
import 'package:tadween/injection_container.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'theme_state.dart';

@LazySingleton()
class ThemeCubit extends Cubit<ThemeState> {
  final CacheService? cacheService;

  ThemeCubit({this.cacheService}) : super(LightAppTheme()) {
    _loadThemeMode();
  }

  bool get isDarkMode => state is DarkAppTheme;

  CacheService get _cacheService {
    if (cacheService != null) return cacheService!;
    // Fallback to GetIt if not injected
    try {
      return sl<CacheService>();
    } catch (e) {
      throw StateError('CacheService not available');
    }
  }

  Future<void> _loadThemeMode() async {
    try {
      final service = _cacheService;
      final savedTheme = await service.getValue<String>('themeMode');
      if (savedTheme == 'dark') {
        emit(DarkAppTheme());
      } else {
        emit(LightAppTheme());
      }
    } catch (e) {
      // If error loading, keep default light theme
    }
  }

  Future<void> initialize() async {
    await _loadThemeMode();
  }

  Future<void> _saveThemeMode(String mode) async {
    try {
      await _cacheService.setValue('themeMode', mode);
    } catch (e) {
      // Ignore save errors
    }
  }

  Future<void> toggleTheme() async {
    if (state is LightAppTheme) {
      emit(DarkAppTheme());
      await _saveThemeMode('dark');
    } else {
      emit(LightAppTheme());
      await _saveThemeMode('light');
    }
  }

  Future<void> setLightTheme() async {
    emit(LightAppTheme());
    await _saveThemeMode('light');
  }

  Future<void> setDarkTheme() async {
    emit(DarkAppTheme());
    await _saveThemeMode('dark');
  }
}
