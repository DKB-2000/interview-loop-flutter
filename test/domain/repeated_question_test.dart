import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/repeated_question.dart';

import '../testing/models.dart';

void main() {
  group('AverageRating', () {
    test('display is one decimal, half-up', () {
      expect(const AverageRating(1.75).display, '1.8');
      expect(const AverageRating(2.46).display, '2.5');
      expect(const AverageRating(49 / 20).display, '2.5'); // 2.4499999…
      expect(const AverageRating(4).display, '4.0');
      expect(const AverageRating(1.04).display, '1.0');
    });

    test('label level comes from the raw value, not the display', () {
      expect(const AverageRating(2.46).rounded, 2); // "2.5 · 불만족"
      expect(const AverageRating(2.5).rounded, 3);
      expect(const AverageRating(3.5).rounded, 4);
      expect(const AverageRating(1.75).rounded, 2);
      expect(const AverageRating(5).rounded, 5);
    });
  });

  group('CategorySummary.fromQuestions', () {
    test('counts distinct company names, like the server', () {
      final summary = CategorySummary.fromQuestions([
        testCategoryQuestion(questionId: 1, applicationId: 1, rating: 1),
        // Re-applied to the same company: another application, same name.
        testCategoryQuestion(questionId: 2, applicationId: 9, rating: 2),
        testCategoryQuestion(
          questionId: 3,
          applicationId: 2,
          companyName: '다솜커머스',
          rating: 2,
        ),
        testCategoryQuestion(
          questionId: 4,
          applicationId: 3,
          companyName: '파랑물류테크',
          rating: 2,
        ),
      ])!;

      expect(summary.companyCount, 3);
      expect(summary.questionCount, 4);
      expect(summary.averageRating.raw, 1.75);
    });

    test('is null for an empty list', () {
      expect(CategorySummary.fromQuestions(const []), isNull);
    });
  });
}
