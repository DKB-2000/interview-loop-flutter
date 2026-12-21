// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '인터뷰 루프';

  @override
  String get navApplications => '지원 내역';

  @override
  String get navRepeatedQuestions => '반복 질문';

  @override
  String get navWeaknessNote => '약점 노트';

  @override
  String get navSettings => '설정';

  @override
  String get comingSoonTitle => '준비 중이에요';

  @override
  String get comingSoonBody => '이 화면은 다음 업데이트에서 추가될 예정이에요.';

  @override
  String get retry => '다시 시도';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get saving => '저장 중';

  @override
  String get delete => '삭제';

  @override
  String get networkErrorBody => '인터넷 연결을 확인한 뒤 다시 시도해 주세요.';

  @override
  String get openLinkFailed => '링크를 열 수 없어요.';

  @override
  String get sourceWanted => '원티드';

  @override
  String get sourceSaramin => '사람인';

  @override
  String get sourceJobkorea => '잡코리아';

  @override
  String get sourceJasoseol => '자소설닷컴';

  @override
  String get sourceCompanySite => '회사 홈페이지';

  @override
  String get sourceHeadhunter => '헤드헌터';

  @override
  String get sourceEtc => '기타';

  @override
  String get stageInterested => '관심';

  @override
  String get stageApplied => '지원 완료';

  @override
  String get stageDocument => '서류 전형';

  @override
  String get stageTest => '필기·코딩 테스트';

  @override
  String get stageAssignment => '과제';

  @override
  String get stagePracticalInterview => '실무 면접';

  @override
  String get stageExecutiveInterview => '임원 면접';

  @override
  String get stageInternship => '인턴십';

  @override
  String get stageOffer => '처우 협의(오퍼)';

  @override
  String get stageOther => '기타';

  @override
  String get resultInProgress => '진행 중';

  @override
  String get resultPassed => '합격';

  @override
  String get resultRejected => '불합격';

  @override
  String get resultWithdrawn => '지원 철회';

  @override
  String get formatOnsite => '대면';

  @override
  String get formatVideo => '화상';

  @override
  String get formatPhone => '전화';

  @override
  String get applicationListTitle => '지원 내역';

  @override
  String get resultFilterGroupLabel => '결과 필터';

  @override
  String get filterAll => '전체';

  @override
  String stageFilterChip(String stage) {
    return '단계: $stage';
  }

  @override
  String stageFilterSemantics(String stage) {
    return '단계 필터, 현재 $stage';
  }

  @override
  String sortSemantics(String sort) {
    return '정렬, 현재 $sort';
  }

  @override
  String get changeTapHint => '변경';

  @override
  String get stageFilterSheetTitle => '단계로 필터';

  @override
  String get stageFilterSheetAll => '전체 단계';

  @override
  String get sortSheetTitle => '정렬';

  @override
  String get sortCreatedAtDesc => '최근 등록순';

  @override
  String get sortUpdatedAtDesc => '최근 수정순';

  @override
  String get sortDeadlineAsc => '마감 임박순';

  @override
  String get sortCompanyNameAsc => '회사명순';

  @override
  String totalCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '총 $countString건';
  }

  @override
  String get resetFilters => '필터 초기화';

  @override
  String get addApplication => '지원 추가';

  @override
  String get deadlineToday => '오늘 마감';

  @override
  String deadlineDays(int days) {
    return '마감 D-$days';
  }

  @override
  String appliedOn(String date) {
    return '지원 $date';
  }

  @override
  String get loadingMore => '더 불러오는 중…';

  @override
  String get loadMoreFailed => '더 불러오지 못했어요';

  @override
  String get listLoadingSemantics => '지원 내역을 불러오는 중';

  @override
  String get listEmptyTitle => '아직 지원 내역이 없어요';

  @override
  String get listEmptyBody => '지원한 회사를 추가하면 면접과 질문을 회사별로 기록할 수 있어요.';

  @override
  String get listEmptyFilteredTitle => '조건에 맞는 지원 내역이 없어요';

  @override
  String listEmptyFilteredBody(String conditions) {
    return '$conditions 조건으로 찾은 결과가 없습니다. 다른 조건을 선택해 보세요.';
  }

  @override
  String quotedCondition(String name) {
    return '‘$name’';
  }

  @override
  String get listErrorTitle => '지원 내역을 불러오지 못했어요';

  @override
  String get listInvalidFilterTitle => '필터 조건이 올바르지 않아요';

  @override
  String get listInvalidFilterBody => '필터를 초기화한 뒤 다시 시도해 주세요.';

  @override
  String applicationCardSemantics(
    String company,
    String position,
    String result,
    String stage,
    String meta,
  ) {
    return '$company, $position, $result, 단계 $stage, $meta';
  }

  @override
  String get editApplication => '지원 내역 수정';

  @override
  String get moreActions => '더보기';

  @override
  String get viewJobPosting => '공고 보기';

  @override
  String get resultLabel => '결과';

  @override
  String get stageLabel => '단계';

  @override
  String get changeResult => '결과 변경';

  @override
  String get changeStage => '단계 변경';

  @override
  String finalSummary(String stage, String result) {
    return '$stage에서 $result';
  }

  @override
  String get stageLockedNotice =>
      '결과가 확정되어 단계를 바꿀 수 없어요. 결과를 ‘진행 중’으로 되돌리면 다시 바꿀 수 있어요.';

  @override
  String get appliedAtLabel => '지원일';

  @override
  String get deadlineLabel => '마감일';

  @override
  String get memoLabel => '메모';

  @override
  String deadlineWithDays(String date, int days) {
    return '$date (D-$days)';
  }

  @override
  String deadlineWithToday(String date) {
    return '$date (오늘)';
  }

  @override
  String get interviewSectionTitle => '면접 기록';

  @override
  String interviewTitle(int round, String format) {
    return '$round차 면접 · $format';
  }

  @override
  String get interviewsEmptyTitle => '아직 면접 기록이 없어요';

  @override
  String get interviewsEmptyBody =>
      '면접을 본 뒤 차수·형식·일시와 후기를 남겨 두면 질문을 모아 볼 수 있어요.';

  @override
  String get interviewsErrorTitle => '면접 기록을 불러오지 못했어요';

  @override
  String get addInterview => '면접 추가';

  @override
  String get interviewsLoadingSemantics => '면접 기록을 불러오는 중';

  @override
  String get detailLoadingSemantics => '지원 내역을 불러오는 중';

  @override
  String get detailNotFoundTitle => '지원 내역을 찾을 수 없어요';

  @override
  String get detailNotFoundBody => '이미 삭제되었을 수 있어요.';

  @override
  String get backToList => '목록으로 돌아가기';

  @override
  String get detailErrorTitle => '지원 내역을 불러오지 못했어요';

  @override
  String get resultSheetTitle => '결과 변경';

  @override
  String resultSheetNotice(String stage) {
    return '합격 · 불합격 · 지원 철회로 바꾸면 단계는 더 이상 바꿀 수 없어요. 현재 단계 ‘$stage’(으)로 기록돼요.';
  }

  @override
  String get stageSheetTitle => '단계 변경';

  @override
  String get stageNameLabel => '단계 상세 이름 (선택)';

  @override
  String get stageNameHelper => '예: 1차 실무 면접, 라이브 코딩';

  @override
  String get saveFailedInline => '저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String resultChanged(String result) {
    return '결과를 ‘$result’(으)로 바꿨어요';
  }

  @override
  String stageChanged(String stage) {
    return '단계를 ‘$stage’(으)로 바꿨어요';
  }

  @override
  String get stageConflict => '이미 결과가 확정되어 단계를 바꾸지 못했어요. 최신 정보로 새로고침했어요.';

  @override
  String get deleteDialogTitle => '지원 내역을 삭제할까요?';

  @override
  String deleteDialogBody(String company, int count) {
    return '‘$company’ 지원 내역과 면접 기록 $count개가 함께 삭제되며, 되돌릴 수 없어요.';
  }

  @override
  String deleteDialogBodyNoInterviews(String company) {
    return '‘$company’ 지원 내역이 삭제되며, 되돌릴 수 없어요.';
  }

  @override
  String get applicationDeleted => '지원 내역을 삭제했어요';

  @override
  String get deleteFailed => '삭제하지 못했어요';

  @override
  String get close => '닫기';

  @override
  String clearField(String field) {
    return '$field 지우기';
  }

  @override
  String get selectTapHint => '선택';

  @override
  String fieldTooLong(int max) {
    return '$max자 이하로 입력해 주세요.';
  }

  @override
  String fieldTooSmall(int min) {
    return '$min 이상으로 입력해 주세요.';
  }

  @override
  String get formCheckInput => '저장하지 못했어요. 입력한 내용을 확인해 주세요.';

  @override
  String get discardDialogTitle => '저장하지 않고 나갈까요?';

  @override
  String get discardDialogBody => '입력한 내용은 저장되지 않아요.';

  @override
  String get keepEditing => '계속 작성';

  @override
  String get discardAndLeave => '나가기';

  @override
  String get applicationCreateTitle => '지원 내역 추가';

  @override
  String get companyNameLabel => '회사명';

  @override
  String get companyNameRequired => '회사명을 입력해 주세요.';

  @override
  String get positionLabel => '포지션';

  @override
  String get positionHelper => '예: 백엔드 개발자 (Java/Spring)';

  @override
  String get positionRequired => '포지션을 입력해 주세요.';

  @override
  String get sourceLabel => '지원 경로';

  @override
  String get sourceRequired => '지원 경로를 선택해 주세요.';

  @override
  String get jobPostingUrlLabel => '공고 링크 (선택)';

  @override
  String get jobPostingUrlHelper => '공고 페이지 주소를 붙여 넣으세요.';

  @override
  String get jobPostingUrlInvalid =>
      '링크 형식이 올바르지 않아요. 예: https://example.com/jobs/1';

  @override
  String get appliedAtFieldLabel => '지원일 (선택)';

  @override
  String get deadlineFieldLabel => '마감일 (선택)';

  @override
  String get appliedAtPickerHelp => '지원일 선택';

  @override
  String get deadlinePickerHelp => '마감일 선택';

  @override
  String get stageFieldLabel => '현재 단계';

  @override
  String get stageRequired => '단계를 선택해 주세요.';

  @override
  String get memoFieldLabel => '메모 (선택)';

  @override
  String get editStageNotice => '단계와 결과는 지원 내역 상세 화면에서 바꿀 수 있어요.';

  @override
  String get applicationCreated => '지원 내역을 추가했어요';

  @override
  String get applicationUpdated => '지원 내역을 수정했어요';

  @override
  String get interviewEditTitle => '면접 기록 수정';

  @override
  String get roundLabel => '면접 차수';

  @override
  String get roundSuffix => '차';

  @override
  String get roundRequired => '면접 차수를 입력해 주세요.';

  @override
  String get roundInvalid => '숫자로 입력해 주세요.';

  @override
  String get formatLabel => '면접 형식';

  @override
  String get formatRequired => '면접 형식을 선택해 주세요.';

  @override
  String get interviewedAtLabel => '면접 일시';

  @override
  String get interviewDateLabel => '날짜';

  @override
  String get interviewTimeLabel => '시간';

  @override
  String get interviewDateRequired => '면접 날짜를 선택해 주세요.';

  @override
  String get interviewTimeRequired => '면접 시간을 선택해 주세요.';

  @override
  String get interviewDatePickerHelp => '면접 날짜 선택';

  @override
  String get interviewTimePickerHelp => '면접 시간 선택';

  @override
  String get reviewLabel => '면접 후기 (선택)';

  @override
  String get reviewHelper => '분위기, 기억에 남는 질문, 아쉬웠던 점을 적어 두세요.';

  @override
  String get deleteInterview => '면접 기록 삭제';

  @override
  String get deleteInterviewDialogTitle => '면접 기록을 삭제할까요?';

  @override
  String deleteInterviewDialogBody(int round) {
    return '‘$round차 면접’ 기록과 이 면접의 질문 기록이 함께 삭제되며, 되돌릴 수 없어요.';
  }

  @override
  String get deleteFailedInline => '삭제하지 못했어요. 다시 시도해 주세요.';

  @override
  String get interviewCreated => '면접 기록을 추가했어요';

  @override
  String get interviewUpdated => '면접 기록을 수정했어요';

  @override
  String get interviewDeleted => '면접 기록을 삭제했어요';

  @override
  String get interviewMissing => '면접 기록을 찾을 수 없어요. 최신 정보로 새로고침했어요.';

  @override
  String get questionTypePersonality => '인성 질문';

  @override
  String get questionTypeJob => '직무 질문';

  @override
  String get questionTypeEtc => '기타 질문';

  @override
  String get questionTypeShortPersonality => '인성';

  @override
  String get questionTypeShortJob => '직무';

  @override
  String get questionTypeShortEtc => '기타';

  @override
  String get rating1 => '매우 불만족';

  @override
  String get rating2 => '불만족';

  @override
  String get rating3 => '보통';

  @override
  String get rating4 => '만족';

  @override
  String get rating5 => '매우 만족';

  @override
  String ratingBadge(String value, String label) {
    return '$value · $label';
  }

  @override
  String ratingSemantics(String value, String label) {
    return '$value점, $label';
  }

  @override
  String categoryPath(String type, String name) {
    return '$type › $name';
  }

  @override
  String roundTitle(int round) {
    return '$round차 면접';
  }

  @override
  String get goBack => '돌아가기';

  @override
  String companyCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString개 회사';
  }

  @override
  String questionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '질문 $countString개';
  }

  @override
  String get averageRatingLabel => '내 평가 평균';

  @override
  String get savedSnack => '저장했어요';

  @override
  String get editInterview => '면접 수정';

  @override
  String interviewMeta(String format, String dateTime) {
    return '$format · $dateTime';
  }

  @override
  String interviewHeaderSemantics(
    String company,
    String position,
    int round,
    String format,
    String dateTime,
  ) {
    return '$company $position, $round차 면접, $format, $dateTime';
  }

  @override
  String interviewHeaderSemanticsNoCompany(
    int round,
    String format,
    String dateTime,
  ) {
    return '$round차 면접, $format, $dateTime';
  }

  @override
  String get reviewSectionTitle => '면접 후기';

  @override
  String get reviewEmpty => '아직 후기를 적지 않았어요';

  @override
  String get writeReview => '후기 쓰기';

  @override
  String get showMore => '더 보기';

  @override
  String get showLess => '접기';

  @override
  String get showMoreReviewSemantics => '면접 후기 더 보기';

  @override
  String get showLessReviewSemantics => '면접 후기 접기';

  @override
  String get questionsSectionTitle => '받은 질문';

  @override
  String get noAnswer => '답변 없음';

  @override
  String questionCardSemantics(
    String type,
    String name,
    String content,
    int rating,
    String label,
  ) {
    return '$type $name. $content. 자기 평가 $rating점, $label.';
  }

  @override
  String get noAnswerSentence => '답변 없음.';

  @override
  String get questionsEmptyTitle => '아직 기록한 질문이 없어요';

  @override
  String get questionsEmptyBody =>
      '기억이 생생할 때 받은 질문과 내 답변을 남겨 두면, 다른 회사에서 같은 종류의 질문이 나왔을 때 모아 볼 수 있어요.';

  @override
  String get questionsErrorTitle => '질문을 불러오지 못했어요';

  @override
  String get questionsLoadingSemantics => '질문을 불러오는 중';

  @override
  String get addQuestion => '질문 추가';

  @override
  String get questionCreated => '질문을 저장했어요';

  @override
  String get interviewNotFoundTitle => '면접 기록을 찾을 수 없어요';

  @override
  String deleteInterviewWithQuestionsBody(
    String company,
    int round,
    int count,
  ) {
    return '‘$company’ $round차 면접 기록과 받은 질문 $count개가 함께 삭제되며, 되돌릴 수 없어요.';
  }

  @override
  String deleteInterviewNoQuestionsBody(String company, int round) {
    return '‘$company’ $round차 면접 기록이 삭제되며, 되돌릴 수 없어요.';
  }

  @override
  String get questionDetailTitle => '질문 기록';

  @override
  String get editQuestion => '질문 수정';

  @override
  String categoryChipSemantics(String type, String name) {
    return '카테고리: $type, $name';
  }

  @override
  String get selfRatingLabel => '자기 평가';

  @override
  String get myAnswerLabel => '내 답변';

  @override
  String get answerEmpty => '아직 답변을 적지 않았어요';

  @override
  String get writeAnswer => '답변 쓰기';

  @override
  String categoryLinkTitle(String name) {
    return '‘$name’ 질문 모아보기';
  }

  @override
  String categoryLinkBody(int count) {
    return '다른 회사 $count곳에서도 이 카테고리 질문을 받았어요';
  }

  @override
  String get categoryLinkSemanticsSuffix => '자세히 보기';

  @override
  String get previousQuestion => '이전 질문';

  @override
  String get nextQuestion => '다음 질문';

  @override
  String pagerPosition(int index, int total) {
    return '$index / $total';
  }

  @override
  String pagerSemantics(int index, int total) {
    return '$total개 중 $index번째 질문';
  }

  @override
  String get deleteQuestionDialogTitle => '이 질문을 삭제할까요?';

  @override
  String get deleteQuestionDialogBody =>
      '답변과 자기 평가도 함께 삭제되고, 반복 질문 집계에서도 빠져요. 되돌릴 수 없어요.';

  @override
  String get questionDeleted => '질문을 삭제했어요';

  @override
  String get questionNotFoundTitle => '질문을 찾을 수 없어요';

  @override
  String get questionFieldLabel => '질문 *';

  @override
  String get questionFieldHint => '받은 질문을 적어 주세요';

  @override
  String charCounter(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$countString / $maxString';
  }

  @override
  String charCounterSemantics(int count, int max) {
    return '$max자 중 $count자';
  }

  @override
  String get categoryFieldLabel => '카테고리 *';

  @override
  String get notSelected => '선택 안 함';

  @override
  String get majorTypeGroupLabel => '대분류';

  @override
  String get categoryTypeHint => '대분류를 고르면 세부 카테고리가 나와요.';

  @override
  String get customCategoriesCaption => '직접 추가한 카테고리';

  @override
  String get addCategory => '카테고리 추가';

  @override
  String categoryGroupSemantics(String type) {
    return '$type 카테고리';
  }

  @override
  String get answerFieldLabel => '내 답변';

  @override
  String get answerFieldHint => '기억나는 만큼 적어 두세요 (나중에 써도 돼요)';

  @override
  String get answerFieldHelper => '면접에서 실제로 한 답변';

  @override
  String get ratingFieldLabel => '자기 평가 *';

  @override
  String get ratingScaleMin => '1 매우 불만족';

  @override
  String get ratingScaleMax => '5 매우 만족';

  @override
  String get requiredHint => '필수';

  @override
  String get questionContentRequired => '질문을 입력하세요.';

  @override
  String get questionContentTooLong => '질문은 500자 이하로 입력하세요.';

  @override
  String get categoryRequired => '카테고리를 선택하세요.';

  @override
  String get answerTooLong => '답변은 3000자 이하로 입력하세요.';

  @override
  String get ratingRequired => '자기 평가를 선택하세요.';

  @override
  String get categoryNameRequired => '카테고리 이름을 입력하세요.';

  @override
  String get categoryNameTooLong => '카테고리 이름은 30자 이하로 입력하세요.';

  @override
  String get categoryGone => '선택한 카테고리가 없어졌어요. 다시 선택해 주세요.';

  @override
  String invalidFieldsSnack(int count) {
    return '확인이 필요한 항목이 $count개 있어요.';
  }

  @override
  String get saveFailed => '저장하지 못했어요';

  @override
  String get interviewGone => '이미 삭제된 면접이에요';

  @override
  String get questionGone => '이미 삭제된 질문이에요';

  @override
  String get categoriesLoadError => '카테고리를 불러오지 못했어요';

  @override
  String get categoriesLoadingSemantics => '카테고리를 불러오는 중';

  @override
  String addCategoryDialogBody(String type) {
    return '‘$type’ 아래에 새 카테고리를 만들어요.';
  }

  @override
  String get categoryNameLabel => '카테고리 이름';

  @override
  String get categoryNameHelper => '추가하면 바로 선택돼요';

  @override
  String get add => '추가';

  @override
  String categoryDuplicate(String name) {
    return '‘$name’ 카테고리가 이미 있어요.';
  }

  @override
  String get selectExistingCategory => '기존 카테고리 선택';

  @override
  String get addCategoryFailed => '카테고리를 추가하지 못했어요. 다시 시도해 주세요.';

  @override
  String categoryAddedAnnouncement(String name) {
    return '‘$name’ 카테고리를 추가하고 선택했어요';
  }

  @override
  String get questionDiscardCreateTitle => '작성한 내용을 버릴까요?';

  @override
  String get questionDiscardEditTitle => '수정한 내용을 버릴까요?';

  @override
  String get questionDiscardBody => '저장하지 않은 내용은 사라져요.';

  @override
  String get keepModifying => '계속 수정';

  @override
  String get discard => '버리기';

  @override
  String repeatedIntroAll(int count) {
    return '같은 카테고리에서 2번 이상 받은 질문 · $count개 카테고리';
  }

  @override
  String repeatedIntroType(String type, int count) {
    return '$type · $count개 카테고리';
  }

  @override
  String get typeFilterGroupLabel => '대분류 필터';

  @override
  String questionCountRecent(int count, String date) {
    return '질문 $count개 · 최근 $date';
  }

  @override
  String repeatedCardSemantics(
    String type,
    String name,
    int companies,
    int questions,
    String average,
    String label,
    String date,
  ) {
    return '$type, $name. $companies개 회사에서 질문 $questions개. 내 평가 평균 $average점, $label. 최근 $date.';
  }

  @override
  String get repeatedEmptyTitle => '아직 반복된 질문이 없어요';

  @override
  String get repeatedEmptyBody =>
      '같은 카테고리의 질문을 2번 이상 기록하면 여기에 모여요. 면접을 볼 때마다 받은 질문을 남겨 보세요.';

  @override
  String get goToApplications => '지원 내역으로 가기';

  @override
  String repeatedEmptyFilteredTitle(String type) {
    return '$type 중 반복된 카테고리가 없어요';
  }

  @override
  String get repeatedEmptyPersonalityBody =>
      '자기소개, 이직 사유 같은 인성 질문을 2번 이상 받으면 여기에 보여요.';

  @override
  String get repeatedEmptyJobBody =>
      '직무 이해, 전문 지식 같은 직무 질문을 2번 이상 받으면 여기에 보여요.';

  @override
  String get repeatedEmptyEtcBody => '처우·연봉, 역질문 같은 기타 질문을 2번 이상 받으면 여기에 보여요.';

  @override
  String get showAll => '전체 보기';

  @override
  String get repeatedErrorTitle => '반복 질문을 불러오지 못했어요';

  @override
  String get repeatedLoadingSemantics => '반복 질문을 불러오는 중';

  @override
  String categoryTypeLine(String type) {
    return '$type 카테고리';
  }

  @override
  String get categoryQuestionsSection => '받은 질문 · 최근 면접 순';

  @override
  String get answerNotWritten => '답변을 적지 않았어요';

  @override
  String roundDateLine(int round, String date) {
    return '$round차 면접 · $date';
  }

  @override
  String categoryQuestionSemantics(
    String company,
    String position,
    int round,
    String date,
    String content,
    int rating,
    String label,
    String answer,
  ) {
    return '$company, $position, $round차 면접, $date. 질문: $content. 자기 평가 $rating점, $label. 답변: $answer.';
  }

  @override
  String categorySummarySemantics(
    String type,
    int companies,
    int questions,
    String average,
    String label,
  ) {
    return '$type 카테고리, $companies개 회사, 질문 $questions개, 내 평가 평균 $average점 $label';
  }

  @override
  String get categoryEmptyTitle => '이 카테고리에 남은 질문이 없어요';

  @override
  String get categoryEmptyBody => '질문이 삭제되었거나 다른 카테고리로 옮겨졌어요.';

  @override
  String get backToRepeated => '반복 질문 목록으로';

  @override
  String get categoryNotFoundTitle => '카테고리를 찾을 수 없어요';
}
