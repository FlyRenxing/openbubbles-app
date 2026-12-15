import 'package:bluebubbles/l10n/app_translations.dart';
import 'package:bluebubbles/l10n/locale_service.dart';

export 'package:bluebubbles/l10n/app_translations.dart';
export 'package:bluebubbles/l10n/locale_service.dart';

/// Lightweight translation helper designed to keep downstream diffs minimal
/// while cleanly translating shared UI wrappers and dynamic templates.
class L10n {
  L10n._();

  static final RegExp _daysPattern = RegExp(r'^(\d+)\s+days?$');
  static final RegExp _hoursPattern = RegExp(r'^(\d+)\s+hours?$');
  static final RegExp _minsPattern = RegExp(r'^(\d+)\s+mins?$');
  static final RegExp _minutesPattern = RegExp(r'^(\d+)\s+minutes?$');
  static final RegExp _secondsPattern = RegExp(r'^(\d+)\s+seconds?$');
  static final RegExp _monthsPattern = RegExp(r'^(\d+)\s+months?$');
  static final RegExp _yearPattern = RegExp(r'^(\d+)\s+years?$');
  static final RegExp _savedToFolderPattern = RegExp(r'^Saved attachment to (.+) folder!$');
  static final RegExp _themeStudioSubtitlePattern = RegExp(
    r'^Customize app colors and font sizes with custom themes\n(.+)$',
  );

  static String tr(String text) {
    if (text.isEmpty || !AppLocaleService.instance.isChinese) {
      return text;
    }

    final exact = zhCnTranslations[text];
    if (exact != null) return exact;

    final trimmed = text.trim();
    if (trimmed != text) {
      final trimmedExact = zhCnTranslations[trimmed];
      if (trimmedExact != null) {
        return text.replaceFirst(trimmed, trimmedExact);
      }
    }

    return _translateDynamic(text);
  }

  static String? trNullable(String? text) => text == null ? null : tr(text);

  static bool matchesQuery(String source, String lowerQuery) {
    if (lowerQuery.isEmpty) return true;
    if (source.toLowerCase().contains(lowerQuery)) return true;
    final translated = tr(source);
    return translated != source && translated.toLowerCase().contains(lowerQuery);
  }

  static String _translateDynamic(String text) {
    final daysMatch = _daysPattern.firstMatch(text);
    if (daysMatch != null) return '${daysMatch.group(1)} 天';

    final hoursMatch = _hoursPattern.firstMatch(text);
    if (hoursMatch != null) return '${hoursMatch.group(1)} 小时';

    final minsMatch = _minsPattern.firstMatch(text);
    if (minsMatch != null) return '${minsMatch.group(1)} 分钟';

    final minutesMatch = _minutesPattern.firstMatch(text);
    if (minutesMatch != null) return '${minutesMatch.group(1)} 分钟';

    final secondsMatch = _secondsPattern.firstMatch(text);
    if (secondsMatch != null) return '${secondsMatch.group(1)} 秒';

    final monthsMatch = _monthsPattern.firstMatch(text);
    if (monthsMatch != null) return '${monthsMatch.group(1)} 个月';

    final yearsMatch = _yearPattern.firstMatch(text);
    if (yearsMatch != null) return '${yearsMatch.group(1)} 年';

    final savedMatch = _savedToFolderPattern.firstMatch(text);
    if (savedMatch != null) return '已将附件保存到 ${savedMatch.group(1)} 文件夹！';

    final themeSubMatch = _themeStudioSubtitlePattern.firstMatch(text);
    if (themeSubMatch != null) return '使用自定义主题调整应用配色与字体大小\n${themeSubMatch.group(1)}';

    return text;
  }
}
