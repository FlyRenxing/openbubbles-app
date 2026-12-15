# OpenBubbles Low-Conflict i18n (`lib/l10n/`)

This fork adds Simplified Chinese (`zh_CN`) internationalization on top of `OpenBubbles/openbubbles-app` (`v2-rustpush`) while keeping upstream diffs minimal so syncing upstream updates remains straightforward.

## Design
- **Isolated localization namespace (`lib/l10n/`)**:
  - `locale_service.dart`: Persists `AppLocaleOption` (`system` / `zh_CN` / `en_US`) in `SharedPreferences` (`openbubbles_app_locale`), syncs `Intl.defaultLocale` and `Get.updateLocale(...)`, and refreshes UI immediately without restart.
  - `app_translations.dart`: Registers `zh_CN` / `zh` maps with `GetMaterialApp`, falling back cleanly to English source strings for any new untranslated upstream text.
  - `l10n.dart`: Provides `L10n.tr(...)` (exact lookup + safe dynamic patterns) and `L10n.matchesQuery(...)` (bilingual Chinese + English settings search).
  - `zh_cn/`: Modular translation catalogs (`zh_common.dart`, `zh_settings.dart`, `zh_chat.dart`, `zh_setup.dart`, `zh_features.dart`).
- **Wrapper-first interception**:
  - Shared UI primitives (`SettingsTile`, `SettingsSwitch`, `SettingsHeader`, `SettingsSubtitle`, `SettingsScaffold`, `SettingsOptions`, `BBAppBar`, `showBBDialog`, `showSnackbar`/`showToast`, `DetailsMenuAction`, `SetupPageTemplate`, `DeliveredIndicator`) translate strings automatically, avoiding edits to ~107 individual settings panel files.
- **Language Switcher**:
  - Available under **Settings -> Appearance -> Language** (`设置 -> 外观设置 -> 语言`).

## Syncing with Upstream
```bash
git fetch upstream v2-rustpush
git merge upstream/v2-rustpush
```
If upstream adds new strings in Settings/Dialogs/Snackbars, simply append new entries to `lib/l10n/zh_cn/*.dart` without editing upstream widget files.
