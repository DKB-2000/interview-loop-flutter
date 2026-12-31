import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/category.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/domain/models/interview_context.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/repeated_question.dart';
import 'package:interview_loop/domain/models/similar_group.dart';
import 'package:interview_loop/domain/models/similar_question.dart';
import 'package:interview_loop/domain/models/weakness_note.dart';

/// "Today" used across tests (decisions.md #20: 2026-12-15, Tuesday).
final testToday = DateTime(2026, 12, 15, 9);

DateTime testClock() => testToday;

/// Builds an [Application] with realistic defaults (fictional companies).
Application testApplication({
  int id = 1,
  String companyName = '새벽소프트',
  String position = '백엔드 개발자 (Java/Spring)',
  ApplicationSource source = ApplicationSource.wanted,
  String? jobPostingUrl = 'https://example.com/jobs/1',
  DateTime? deadline,
  DateTime? appliedAt,
  StageType stageType = StageType.practicalInterview,
  String? stageName = '1차 실무 면접',
  ApplicationResult result = ApplicationResult.inProgress,
  String? memo,
}) {
  return Application(
    id: id,
    companyName: companyName,
    position: position,
    source: source,
    jobPostingUrl: jobPostingUrl,
    deadline: deadline,
    appliedAt: appliedAt ?? DateTime(2026, 12, 2),
    stageType: stageType,
    stageName: stageName,
    result: result,
    memo: memo,
    createdAt: DateTime(2026, 12, 2, 10),
    updatedAt: DateTime(2026, 12, 10, 18),
  );
}

/// Copies [application] with a new result and/or stage.
Application copyApplication(
  Application application, {
  ApplicationResult? result,
  StageType? stageType,
  String? stageName,
  bool clearStageName = false,
}) {
  return Application(
    id: application.id,
    companyName: application.companyName,
    position: application.position,
    source: application.source,
    jobPostingUrl: application.jobPostingUrl,
    deadline: application.deadline,
    appliedAt: application.appliedAt,
    stageType: stageType ?? application.stageType,
    stageName: clearStageName ? null : (stageName ?? application.stageName),
    result: result ?? application.result,
    memo: application.memo,
    createdAt: application.createdAt,
    updatedAt: application.updatedAt,
  );
}

/// Builds an [Interview].
Interview testInterview({
  int id = 1,
  int applicationId = 1,
  int round = 1,
  InterviewFormat format = InterviewFormat.video,
  DateTime? interviewedAt,
  String? review = '프로젝트 경험을 깊게 물어봤다.',
}) {
  return Interview(
    id: id,
    applicationId: applicationId,
    round: round,
    format: format,
    interviewedAt: interviewedAt ?? DateTime(2026, 12, 10, 14),
    review: review,
  );
}

/// Built-in categories as seeded by the backend (CategoryInitializer), plus
/// one user category per [custom] entry. Ids follow server order.
List<Category> testCategories({
  List<(QuestionType, String)> custom = const [],
}) {
  const builtIn = <QuestionType, List<String>>{
    QuestionType.personality: [
      '자기소개',
      '지원 동기',
      '성격·장단점',
      '협업·갈등',
      '실패·극복 경험',
      '가치관·커리어 목표',
      '이직 사유',
    ],
    QuestionType.job: [
      '직무 이해',
      '경력·프로젝트 경험',
      '전문 지식',
      '문제 해결 사례',
      '성과·기여',
      '업무 방식',
    ],
    QuestionType.etc: ['처우·연봉', '근무 조건·입사 가능일', '회사·산업 관심', '역질문'],
  };
  var id = 0;
  return [
    for (final entry in builtIn.entries)
      for (final name in entry.value)
        Category(id: ++id, type: entry.key, name: name, builtIn: true),
    for (final (type, name) in custom)
      Category(id: ++id, type: type, name: name, builtIn: false),
  ];
}

/// Builds a [Question] (default: 직무 질문 › 문제 해결 사례, id 11).
Question testQuestion({
  int id = 1,
  int interviewId = 1,
  QuestionType questionType = QuestionType.job,
  int categoryId = 11,
  String categoryName = '문제 해결 사례',
  String content = '장애를 해결한 경험을 말해 주세요.',
  String? answer = '결제 서버 타임아웃을 추적해 커넥션 풀을 조정했습니다.',
  int rating = 2,
}) {
  return Question(
    id: id,
    interviewId: interviewId,
    questionType: questionType,
    categoryId: categoryId,
    categoryName: categoryName,
    content: content,
    answer: answer,
    rating: rating,
  );
}

/// Context of interview 1 of application 1 (새벽소프트, 2차 화상).
InterviewContext testInterviewContext({
  int applicationId = 1,
  int interviewId = 1,
  String companyName = '새벽소프트',
  int round = 2,
  InterviewFormat? format = InterviewFormat.video,
}) {
  return InterviewContext(
    applicationId: applicationId,
    interviewId: interviewId,
    companyName: companyName,
    round: round,
    interviewedAt: DateTime(2026, 12, 10, 14),
    format: format,
  );
}

/// Builds a [RepeatedCategory].
RepeatedCategory testRepeatedCategory({
  int categoryId = 7,
  QuestionType questionType = QuestionType.personality,
  String categoryName = '이직 사유',
  int questionCount = 5,
  int companyCount = 4,
  double averageRating = 1.8,
  DateTime? lastAskedAt,
}) {
  return RepeatedCategory(
    categoryId: categoryId,
    questionType: questionType,
    categoryName: categoryName,
    questionCount: questionCount,
    companyCount: companyCount,
    averageRating: AverageRating(averageRating),
    lastAskedAt: lastAskedAt ?? DateTime(2026, 12, 13, 14),
  );
}

/// Builds a [CategoryQuestion].
CategoryQuestion testCategoryQuestion({
  int questionId = 1,
  int applicationId = 1,
  int interviewId = 1,
  String companyName = '새벽소프트',
  String position = '백엔드 개발자',
  int round = 1,
  DateTime? interviewedAt,
  String content = '이직하려는 이유가 무엇인가요?',
  String? answer = '더 큰 트래픽을 다뤄 보고 싶습니다.',
  int rating = 2,
}) {
  return CategoryQuestion(
    questionId: questionId,
    content: content,
    answer: answer,
    rating: rating,
    interviewId: interviewId,
    round: round,
    interviewedAt: interviewedAt ?? DateTime(2026, 12, 13, 14),
    applicationId: applicationId,
    companyName: companyName,
    position: position,
  );
}

/// Builds a [SimilarQuestion] (default: 파랑물류테크 1차, 직무 질문 › 문제
/// 해결 사례, rating 3).
SimilarQuestion testSimilarQuestion({
  int questionId = 21,
  String content = '주문이 몰리는 시간대에 서버가 버티지 못하면 어떻게 하실 건가요?',
  int rating = 3,
  QuestionType questionType = QuestionType.job,
  String categoryName = '문제 해결 사례',
  int interviewId = 4,
  int round = 1,
  DateTime? interviewedAt,
  int applicationId = 3,
  String companyName = '파랑물류테크',
  String position = '백엔드 개발자',
}) {
  return SimilarQuestion(
    questionId: questionId,
    content: content,
    rating: rating,
    questionType: questionType,
    categoryName: categoryName,
    interviewId: interviewId,
    round: round,
    interviewedAt: interviewedAt ?? DateTime(2026, 12, 18, 10),
    applicationId: applicationId,
    companyName: companyName,
    position: position,
  );
}

/// READY with [items].
SimilarQuestions readySimilar(List<SimilarQuestion> items) =>
    SimilarQuestions(status: SimilarStatus.ready, items: items);

/// PENDING (no items).
const pendingSimilar = SimilarQuestions(
  status: SimilarStatus.pending,
  items: [],
);

/// Builds a [SimilarGroup] (default: 4 companies, 5 questions, 직무 질문 ›
/// 문제 해결 사례 plus one other category, average 2.6).
SimilarGroup testSimilarGroup({
  int groupId = 31,
  String representativeContent = '트래픽이 갑자기 몰리면 어떻게 대응하나요?',
  List<GroupCategory> categories = const [
    GroupCategory(questionType: QuestionType.job, categoryName: '문제 해결 사례'),
    GroupCategory(questionType: QuestionType.job, categoryName: '전문 지식'),
  ],
  int questionCount = 5,
  int companyCount = 4,
  double? averageRating = 2.6,
  DateTime? lastAskedAt,
}) {
  return SimilarGroup(
    groupId: groupId,
    representativeContent: representativeContent,
    categories: categories,
    questionCount: questionCount,
    companyCount: companyCount,
    averageRating: averageRating == null ? null : AverageRating(averageRating),
    lastAskedAt: lastAskedAt ?? DateTime(2026, 12, 18, 10),
  );
}

/// Builds a [SimilarGroupMember] (12's item plus a category).
SimilarGroupMember testGroupMember({
  int questionId = 21,
  String companyName = '파랑물류테크',
  String position = '백엔드 개발자',
  String content = '주문이 몰리는 시간대에 서버가 버티지 못하면 어떻게 하실 건가요?',
  String? answer = '큐를 두고 주문을 비동기로 처리하겠다고 답했습니다.',
  int rating = 3,
  QuestionType questionType = QuestionType.job,
  String categoryName = '문제 해결 사례',
  DateTime? interviewedAt,
}) {
  return SimilarGroupMember(
    question: testCategoryQuestion(
      questionId: questionId,
      applicationId: 3,
      interviewId: 4,
      companyName: companyName,
      position: position,
      content: content,
      answer: answer,
      rating: rating,
      interviewedAt: interviewedAt ?? DateTime(2026, 12, 18, 10),
    ),
    questionType: questionType,
    categoryName: categoryName,
  );
}

/// Builds a [WeaknessNote] (default: 새벽소프트 2차, 2026-12-14, rating 2,
/// one company, not prepared).
WeaknessNote testWeaknessNote({
  int questionId = 1,
  String content = '이직하려는 이유가 무엇인가요?',
  String companyName = '새벽소프트',
  int round = 2,
  int rating = 2,
  int companyCount = 1,
  bool prepared = false,
  DateTime? interviewedAt,
}) {
  return WeaknessNote(
    question: testCategoryQuestion(
      questionId: questionId,
      content: content,
      companyName: companyName,
      round: round,
      rating: rating,
      interviewedAt: interviewedAt ?? DateTime(2026, 12, 14, 10),
    ),
    companyCount: companyCount,
    prepared: prepared,
  );
}

/// The mockup's six items: ids 1–4 not prepared, 5–6 prepared.
List<WeaknessNote> testWeaknessNotes() => [
  testWeaknessNote(
    questionId: 5,
    content: '가장 어려웠던 프로젝트와 그 안에서 본인의 역할은 무엇이었나요?',
    companyName: '이음헬스케어',
    round: 1,
    rating: 1,
    companyCount: 2,
    prepared: true,
    interviewedAt: DateTime(2026, 12, 1, 10),
  ),
  testWeaknessNote(
    questionId: 3,
    content: '결제 승인이 중복으로 일어나지 않게 하려면 어떻게 설계하나요?',
    companyName: '다솜커머스',
    round: 1,
    rating: 1,
    interviewedAt: DateTime(2026, 11, 25, 10),
  ),
  testWeaknessNote(companyCount: 4),
  testWeaknessNote(
    questionId: 4,
    content: '최근에 겪은 장애와 그 이후 회고 내용을 말씀해 주세요.',
    companyName: '솔빛게임즈',
    round: 1,
    interviewedAt: DateTime(2026, 11, 28, 10),
  ),
  testWeaknessNote(
    questionId: 2,
    content: '트래픽이 갑자기 10배로 늘면 어떤 순서로 대응하시겠어요?',
    companyCount: 3,
  ),
  testWeaknessNote(
    questionId: 6,
    content: '트랜잭션 격리 수준별 차이를 설명해 주세요.',
    companyName: '다솜커머스',
    round: 1,
    prepared: true,
    interviewedAt: DateTime(2026, 11, 25, 9),
  ),
];
