import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/similar_group.dart';
import 'package:interview_loop/ui/similar_group_detail/view_models/similar_group_detail_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeSimilarQuestionRepository similar;

  SimilarGroupDetailViewModel create({SimilarGroup? initialGroup}) {
    final viewModel = SimilarGroupDetailViewModel(
      groupId: 31,
      repository: similar,
      initialGroup: initialGroup,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() {
    similar = FakeSimilarQuestionRepository(
      groupDetails: {
        31: SimilarGroupDetail(
          group: testSimilarGroup(),
          members: [
            testGroupMember(),
            testGroupMember(questionId: 23, categoryName: '전문 지식'),
          ],
        ),
      },
    );
  });

  test('the response replaces the initial group; members in order', () async {
    final viewModel = create(initialGroup: testSimilarGroup(companyCount: 9));
    expect(viewModel.group?.companyCount, 9);
    expect(viewModel.loaded, isFalse);

    await viewModel.load.execute();

    expect(similar.groupDetailCalls, [31]);
    expect(viewModel.loaded, isTrue);
    expect(viewModel.group?.companyCount, 4);
    expect(viewModel.members.map((m) => m.question.questionId), [21, 23]);
    expect(viewModel.members.last.questionType, QuestionType.job);
    expect(viewModel.members.last.categoryName, '전문 지식');
  });

  test('a stale id is not found', () async {
    similar.groupDetails = {};
    final viewModel = create();

    await viewModel.load.execute();

    expect(viewModel.isNotFound, isTrue);
    expect(viewModel.loaded, isFalse);
  });

  test('a network error is not "not found"; retry recovers', () async {
    similar.groupDetailError = const NetworkException();
    final viewModel = create();

    await viewModel.load.execute();
    expect(viewModel.load.error, isTrue);
    expect(viewModel.isNotFound, isFalse);

    similar.groupDetailError = null;
    await viewModel.load.execute();
    expect(viewModel.loaded, isTrue);
  });

  test('refreshAfterChange marks changed and can land on 404', () async {
    final viewModel = create();
    await viewModel.load.execute();
    expect(viewModel.changed, isFalse);

    similar.groupDetails = {};
    await viewModel.refreshAfterChange();

    expect(viewModel.changed, isTrue);
    expect(viewModel.isNotFound, isTrue);
  });
}
