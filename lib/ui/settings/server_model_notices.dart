import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';

/// Name shown on Flutter's license page (handoff 14 frame 9).
const licensePageApplicationName = 'interview-loop';

/// Full text of CC BY-SA 4.0 (Korean deed).
final ccBySa40Url = Uri.parse(
  'https://creativecommons.org/licenses/by-sa/4.0/deed.ko',
);

const _ccBySa40Name = 'CC BY-SA 4.0';

/// Attribution for one model the server uses (not bundled in the app).
/// CC BY-SA 4.0 requires credit, a license link and an indication of
/// changes (handoff 14).
class ServerModelNotice {
  const ServerModelNotice({
    required this.modelId,
    required this.rows,
    required this.sourceUrl,
  });

  /// Hugging Face model id, e.g. "jhgan/ko-sroberta-multitask".
  final String modelId;

  /// Key/value rows of the card (만든 이, 라이선스, 변경 사항 or 관계).
  final List<({String key, String value})> rows;
  final Uri sourceUrl;
}

/// The server-side similarity model and its base model, in card order.
///
/// The klue/roberta-base license is stated by the KLUE GitHub repository;
/// the Hugging Face card shows no license tag (handoff 14 open question 3).
List<ServerModelNotice> serverModelNotices(AppLocalizations l10n) => [
  ServerModelNotice(
    modelId: 'jhgan/ko-sroberta-multitask',
    rows: [
      (key: l10n.licenseAuthorKey, value: 'jhgan'),
      (key: l10n.licenseLicenseKey, value: _ccBySa40Name),
      (key: l10n.licenseChangesKey, value: l10n.koSrobertaChanges),
    ],
    sourceUrl: Uri.parse('https://huggingface.co/jhgan/ko-sroberta-multitask'),
  ),
  ServerModelNotice(
    modelId: 'klue/roberta-base',
    rows: [
      (key: l10n.licenseAuthorKey, value: l10n.klueRobertaAuthor),
      (key: l10n.licenseLicenseKey, value: _ccBySa40Name),
      (key: l10n.licenseRelationKey, value: l10n.klueRobertaRelation),
    ],
    sourceUrl: Uri.parse('https://huggingface.co/klue/roberta-base'),
  ),
];

/// The same notices as [LicenseEntry]s for Flutter's license page, so it is
/// complete on its own (handoff 14 frame 9 item 6).
Iterable<LicenseEntry> serverModelLicenseEntries(AppLocalizations l10n) sync* {
  for (final notice in serverModelNotices(l10n)) {
    final text = [
      l10n.licensesServerModelsBody,
      for (final row in notice.rows) '${row.key}: ${row.value}',
      '${l10n.licenseSourceKey}: ${notice.sourceUrl}',
      '$ccBySa40Url',
    ].join('\n\n'); // A blank line separates paragraphs.
    yield LicenseEntryWithLineBreaks([notice.modelId], text);
  }
}
