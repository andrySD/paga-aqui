import 'package:flutter/widgets.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:upgrader/upgrader.dart';

/// [UpgraderMessages] backed by our gen-l10n strings (es + en).
final class AppUpgraderMessages extends UpgraderMessages {
  AppUpgraderMessages(this._l10n) : super(code: _l10n.localeName);

  final AppLocalizations _l10n;

  static AppUpgraderMessages? fromContext(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return null;
    return AppUpgraderMessages(l10n);
  }

  @override
  String get title => _l10n.upgradeDialogTitle;

  @override
  String get body => _l10n.upgradeDialogBody(
    '{{appName}}',
    '{{currentAppStoreVersion}}',
    '{{currentInstalledVersion}}',
  );

  @override
  String get prompt => _l10n.upgradeDialogPrompt;

  @override
  String get releaseNotes => _l10n.upgradeDialogReleaseNotes;

  @override
  String get buttonTitleIgnore => _l10n.upgradeDialogIgnore;

  @override
  String get buttonTitleLater => _l10n.upgradeDialogLater;

  @override
  String get buttonTitleUpdate => _l10n.upgradeDialogUpdate;
}
