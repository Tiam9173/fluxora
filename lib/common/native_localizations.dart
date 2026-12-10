import 'package:fluxora/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'system.dart';

/// App-owned native menu titles use the same ARB source as Flutter.
Map<String, String> nativeMenuLabels(AppLocalizations l10n) => {
  'fluxora.1Xt-HY-uBw': 'Fluxora',
  'fluxora.5kV-Vb-QxS': l10n.nativeAbout,
  'fluxora.BOF-NM-1cW': l10n.settings,
  'fluxora.NMo-om-nkz': l10n.nativeServices,
  'fluxora.Olw-nP-bQN': l10n.nativeHide,
  'fluxora.Vdr-fp-XzO': l10n.nativeHideOthers,
  'fluxora.Kd2-mp-pUS': l10n.nativeShowAll,
  'fluxora.4sb-4s-VLi': l10n.nativeQuit,
  'fluxora.5QF-Oa-p0T': l10n.edit,
  'fluxora.dRJ-4n-Yzg': l10n.undo,
  'fluxora.6dh-zS-Vam': l10n.redo,
  'fluxora.uRl-iY-unG': l10n.cut,
  'fluxora.x3v-GG-iWU': l10n.copy,
  'fluxora.gVA-U4-sdL': l10n.paste,
  'fluxora.WeT-3V-zwk': l10n.nativePasteMatch,
  'fluxora.pa3-QI-u2k': l10n.delete,
  'fluxora.Ruw-6m-B2m': l10n.selectAll,
  'fluxora.4EN-yA-p0u': l10n.nativeFind,
  'fluxora.Xz5-n4-O0W': l10n.nativeFind,
  'fluxora.YEy-JH-Tfz': l10n.nativeFindReplace,
  'fluxora.q09-fT-Sye': l10n.nativeFindNext,
  'fluxora.OwM-mh-QMV': l10n.nativeFindPrevious,
  'fluxora.buJ-ug-pKt': l10n.nativeFindSelection,
  'fluxora.S0p-oC-mLd': l10n.nativeJumpSelection,
  'fluxora.Dv1-io-Yv7': l10n.nativeSpellingGrammar,
  'fluxora.HFo-cy-zxI': l10n.nativeShowSpelling,
  'fluxora.hz2-CU-CR7': l10n.nativeCheckDocument,
  'fluxora.rbD-Rh-wIN': l10n.nativeCheckTyping,
  'fluxora.mK6-2p-4JG': l10n.nativeCheckGrammar,
  'fluxora.78Y-hA-62v': l10n.nativeCorrectSpelling,
  'fluxora.9ic-FL-obx': l10n.nativeSubstitutions,
  'fluxora.z6F-FW-3nz': l10n.nativeShowSubstitutions,
  'fluxora.9yt-4B-nSM': l10n.nativeSmartCopy,
  'fluxora.hQb-2v-fYv': l10n.nativeSmartQuotes,
  'fluxora.rgM-f4-ycn': l10n.nativeSmartDashes,
  'fluxora.cwL-P1-jid': l10n.nativeSmartLinks,
  'fluxora.tRr-pd-1PS': l10n.nativeDataDetectors,
  'fluxora.HFQ-gK-NFA': l10n.nativeTextReplacement,
  'fluxora.2oI-Rn-ZJC': l10n.nativeTransformations,
  'fluxora.vmV-6d-7jI': l10n.nativeUpperCase,
  'fluxora.d9M-CD-aMd': l10n.nativeLowerCase,
  'fluxora.UEZ-Bs-lqG': l10n.nativeCapitalize,
  'fluxora.xrE-MZ-jX0': l10n.nativeSpeech,
  'fluxora.Ynk-f8-cLZ': l10n.nativeStartSpeaking,
  'fluxora.Oyz-dy-DGm': l10n.nativeStopSpeaking,
  'fluxora.H8h-7b-M4v': l10n.view,
  'fluxora.4J7-dP-txa': l10n.nativeFullScreen,
  'fluxora.aUF-d1-5bR': l10n.nativeWindow,
  'fluxora.GdB-WA-Lfw': l10n.nativeCloseWindow,
  'fluxora.OY7-WF-poV': l10n.minimize,
  'fluxora.R4o-n2-Eq4': l10n.uiZoom,
  'fluxora.LE2-aR-0XJ': l10n.nativeBringAllFront,
  'fluxora.EPT-qC-fAb': l10n.nativeHelp,
};

Future<void> syncNativeMenuLabels(AppLocalizations l10n) async {
  if (!system.isMacOS) return;
  await const MethodChannel(
    'fluxora/localization',
  ).invokeMethod<void>('updateMenu', nativeMenuLabels(l10n));
}
