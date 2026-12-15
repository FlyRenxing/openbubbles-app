import 'dart:ui';

import 'package:bluebubbles/services/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLocaleOption {
  system('system', 'System Default'),
  zhCN('zh_CN', '简体中文'),
  enUS('en_US', 'English');

  const AppLocaleOption(this.code, this.label);

  final String code;
  final String label;

  static AppLocaleOption fromCode(String? code) {
    for (final option in AppLocaleOption.values) {
      if (option.code == code) return option;
    }
    return AppLocaleOption.system;
  }
}

class AppLocaleService {
  AppLocaleService._();

  static final AppLocaleService instance = AppLocaleService._();

  static const String _prefsKey = 'openbubbles_app_locale';
  static const Locale zhCnLocale = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN');
  static const Locale enUsLocale = Locale('en', 'US');

  static const List<Locale> supportedLocales = [enUsLocale, zhCnLocale, Locale('zh', 'CN'), Locale('zh')];

  final Rx<AppLocaleOption> currentOption = AppLocaleOption.system.obs;

  Locale get resolvedLocale {
    switch (currentOption.value) {
      case AppLocaleOption.zhCN:
        return zhCnLocale;
      case AppLocaleOption.enUS:
        return enUsLocale;
      case AppLocaleOption.system:
        final systemLocale = PlatformDispatcher.instance.locale;
        return systemLocale.languageCode == 'zh' ? zhCnLocale : enUsLocale;
    }
  }

  bool get isChinese => resolvedLocale.languageCode == 'zh';

  String get intlLocaleName => isChinese ? 'zh_CN' : 'en_US';

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      currentOption.value = AppLocaleOption.fromCode(prefs.getString(_prefsKey));
    } catch (_) {
      currentOption.value = AppLocaleOption.system;
    }
    Intl.defaultLocale = intlLocaleName;
  }

  Future<void> setOption(AppLocaleOption option) async {
    if (currentOption.value == option) return;
    currentOption.value = option;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, option.code);
    } catch (_) {}
    applyCurrentLocale();
  }

  void handleSystemLocaleChanged() {
    if (currentOption.value == AppLocaleOption.system) {
      applyCurrentLocale();
    }
  }

  void applyCurrentLocale() {
    Intl.defaultLocale = intlLocaleName;
    Get.updateLocale(resolvedLocale);
    try {
      EventDispatcherSvc.emit('refresh-all', null);
    } catch (_) {}
  }
}
