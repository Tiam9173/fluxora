import 'app_localizations.dart';
import '../models/media_unlock.dart';

String mediaUnlockStatusLabel(
  MediaUnlockStatus status, [
  MediaPlatform? platform,
  String? testingLabel,
]) => switch (status) {
  MediaUnlockStatus.unlocked =>
    platform?.category == MediaCategory.streaming
        ? appLocalizations.mediaUnlocked
        : appLocalizations.unlocked,
  MediaUnlockStatus.limited =>
    platform?.category == MediaCategory.streaming
        ? appLocalizations.limitedUnlock
        : appLocalizations.flagged,
  MediaUnlockStatus.flagged => appLocalizations.flagged,
  MediaUnlockStatus.blocked => appLocalizations.notUnlocked,
  MediaUnlockStatus.failed => appLocalizations.checkFailed,
  MediaUnlockStatus.testing => testingLabel ?? appLocalizations.testing,
  MediaUnlockStatus.unknown => '-',
};
