import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';

/// Name shown on Flutter's license page (handoff 14 frame 9).
const licensePageApplicationName = 'interview-loop';

/// Full text of CC BY-SA 4.0 (Korean deed).
final ccBySa40Url = Uri.parse(
  'https://creativecommons.org/licenses/by-sa/4.0/deed.ko',
);

const _ccBySa40Name = 'CC BY-SA 4.0';

/// What a notice credits; decides the card's link label.
enum ServerNoticeKind { model, dataset }

/// Attribution for one model or dataset the server uses (not bundled in
/// the app). CC BY-SA 4.0 requires credit, a license link and an
/// indication of changes (handoff 14).
class ServerModelNotice {
  const ServerModelNotice({
    required this.modelId,
    required this.rows,
    required this.sourceUrl,
    this.kind = ServerNoticeKind.model,
    this.citation,
  });

  /// Hugging Face model id (e.g. "jhgan/ko-sroberta-multitask") or the
  /// dataset name.
  final String modelId;

  /// Key/value rows of the card (만든 이, 라이선스, 변경 사항 or 관계, 논문).
  final List<({String key, String value})> rows;
  final Uri sourceUrl;
  final ServerNoticeKind kind;

  /// Full citation, for the LicenseRegistry text.
  final String? citation;
}

/// The server-side similarity model, its base model and its training
/// datasets, in card order.
///
/// License sources (checked 2026-12-29), all CC BY-SA 4.0:
/// - ko-sroberta-multitask: LICENSE file of
///   https://github.com/jhgan00/ko-sentence-transformers
/// - klue/roberta-base: License.md and README of
///   https://github.com/KLUE-benchmark/KLUE
/// - KorNLI and KorSTS: LICENSE file and README of
///   https://github.com/kakaobrain/kor-nlu-datasets
///
/// The Hugging Face model pages state no license, so for the two models this
/// relies on their project repositories.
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
  ServerModelNotice(
    modelId: 'KorNLI · KorSTS',
    kind: ServerNoticeKind.dataset,
    rows: [
      (key: l10n.licenseAuthorKey, value: 'Kakao Brain'),
      (key: l10n.licenseLicenseKey, value: _ccBySa40Name),
      (key: l10n.licenseRelationKey, value: l10n.korNluDatasetsRelation),
      (key: l10n.licensePaperKey, value: 'Ham et al., 2020 (arXiv:2004.03289)'),
    ],
    sourceUrl: Uri.parse('https://github.com/kakaobrain/kor-nlu-datasets'),
    citation:
        'Ham, J., Choe, Y. J., Park, K., Choi, I., & Soh, H. (2020). '
        '"KorNLI and KorSTS: New Benchmark Datasets for Korean Natural '
        'Language Understanding." arXiv:2004.03289.',
  ),
];

/// The same notices as [LicenseEntry]s for Flutter's license page, so it is
/// complete on its own (handoff 14 frame 9 item 6).
Iterable<LicenseEntry> serverModelLicenseEntries(AppLocalizations l10n) sync* {
  for (final notice in serverModelNotices(l10n)) {
    final text = [
      // A dataset trained the model; the server does not use it.
      if (notice.kind == ServerNoticeKind.model) l10n.licensesServerModelsBody,
      for (final row in notice.rows) '${row.key}: ${row.value}',
      '${l10n.licenseSourceKey}: ${notice.sourceUrl}',
      if (notice.citation case final citation?)
        '${l10n.licenseCitationKey}: $citation',
      '$ccBySa40Url',
    ].join('\n\n'); // A blank line separates paragraphs.
    yield LicenseEntryWithLineBreaks([notice.modelId], text);
  }
}
