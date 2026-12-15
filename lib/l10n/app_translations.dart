import 'package:bluebubbles/l10n/zh_cn/zh_chat.dart';
import 'package:bluebubbles/l10n/zh_cn/zh_common.dart';
import 'package:bluebubbles/l10n/zh_cn/zh_features.dart';
import 'package:bluebubbles/l10n/zh_cn/zh_settings.dart';
import 'package:bluebubbles/l10n/zh_cn/zh_setup.dart';
import 'package:get/get.dart';

final Map<String, String> zhCnTranslations = <String, String>{
  ...zhCommon,
  ...zhSettings,
  ...zhChat,
  ...zhSetup,
  ...zhFeatures,
};

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {'zh_CN': zhCnTranslations, 'zh': zhCnTranslations};
}
