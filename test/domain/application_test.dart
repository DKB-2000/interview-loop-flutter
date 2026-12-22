import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/application.dart';

import '../testing/models.dart';

void main() {
  group('deadlineDaysLeft', () {
    test('counts calendar days while in progress', () {
      final app = testApplication(deadline: DateTime(2026, 12, 18));
      expect(app.deadlineDaysLeft(testToday), 3);
    });

    test('is 0 on the deadline day', () {
      final app = testApplication(deadline: DateTime(2026, 12, 15));
      expect(app.deadlineDaysLeft(testToday), 0);
    });

    test('is null when past, missing or final', () {
      expect(
        testApplication(deadline: DateTime(2026, 12, 14))
            .deadlineDaysLeft(testToday),
        isNull,
      );
      expect(testApplication().deadlineDaysLeft(testToday), isNull);
      expect(
        testApplication(
          deadline: DateTime(2026, 12, 18),
          result: ApplicationResult.passed,
        ).deadlineDaysLeft(testToday),
        isNull,
      );
    });
  });

  test('stage is locked only for final results', () {
    expect(testApplication().isStageLocked, isFalse);
    for (final result in [
      ApplicationResult.passed,
      ApplicationResult.rejected,
      ApplicationResult.withdrawn,
    ]) {
      expect(testApplication(result: result).isStageLocked, isTrue);
    }
  });

  group('jobPostingUri', () {
    test('adds https when the scheme is missing', () {
      expect(
        testApplication(jobPostingUrl: 'www.example.com/a').jobPostingUri,
        Uri.parse('https://www.example.com/a'),
      );
    });

    test('rejects blank and non-web links', () {
      expect(testApplication(jobPostingUrl: '  ').jobPostingUri, isNull);
      expect(testApplication(jobPostingUrl: null).jobPostingUri, isNull);
      expect(
        testApplication(jobPostingUrl: 'javascript://x').jobPostingUri,
        isNull,
      );
    });
  });

  test('unknown enum values fall back safely', () {
    expect(StageType.fromApiValue('NEW_STAGE'), StageType.other);
    expect(ApplicationSource.fromApiValue('LINKEDIN'), ApplicationSource.etc);
    expect(ApplicationResult.tryFromApiValue('ON_HOLD'), isNull);
  });

  group('job posting link (decisions.md #55)', () {
    test('normalize trims and prepends https:// without a scheme', () {
      expect(
        normalizeJobPostingUrl('  www.wanted.co.kr/wd/1 '),
        'https://www.wanted.co.kr/wd/1',
      );
      expect(
        normalizeJobPostingUrl('http://example.com'),
        'http://example.com',
      );
      expect(normalizeJobPostingUrl('   '), isNull);
      expect(normalizeJobPostingUrl(null), isNull);
    });

    test('whitespace inside is detected; outer spaces are not', () {
      expect(jobPostingUrlHasWhitespace('example.com/a b'), isTrue);
      expect(jobPostingUrlHasWhitespace(' example.com/ab '), isFalse);
    });
  });
}
