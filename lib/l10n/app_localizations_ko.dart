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
  String fieldTooLong(int max) {
    return '$max자 이하로 입력해 주세요.';
  }

  @override
  String fieldTooSmall(int min) {
    return '$min 이상으로 입력해 주세요.';
  }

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
  String get companyNameLabel => '회사명 *';

  @override
  String get companyNameRequired => '회사명은 필수입니다.';

  @override
  String get positionLabel => '포지션 *';

  @override
  String get positionRequired => '포지션은 필수입니다.';

  @override
  String get sourceLabel => '지원 경로';

  @override
  String get sourceRequired => '지원 경로는 필수입니다.';

  @override
  String get jobPostingUrlLabel => '공고 링크';

  @override
  String get jobPostingUrlHelper => '주소만 붙여 넣으면 돼요. https://는 자동으로 붙여요';

  @override
  String get jobPostingUrlInvalid => '링크에 공백이 있어요. 주소를 다시 확인해 주세요.';

  @override
  String get appliedAtFieldLabel => '지원일';

  @override
  String get deadlineFieldLabel => '마감일';

  @override
  String get appliedAtPickerHelp => '지원일 선택';

  @override
  String get deadlinePickerHelp => '마감일 선택';

  @override
  String get stageFieldLabel => '현재 단계';

  @override
  String get stageRequired => '단계는 필수입니다.';

  @override
  String get memoFieldLabel => '메모';

  @override
  String get editStageNotice => '단계는 지원 내역 화면의 ‘단계 변경’에서 바꿀 수 있어요.';

  @override
  String get applicationCreated => '지원 내역을 추가했어요';

  @override
  String get interviewEditTitle => '면접 수정';

  @override
  String get roundLabel => '면접 차수';

  @override
  String get roundSuffix => '차';

  @override
  String get roundRequired => '면접 차수는 필수입니다.';

  @override
  String get formatLabel => '면접 형식';

  @override
  String get formatRequired => '면접 형식은 필수입니다.';

  @override
  String get interviewDateLabel => '날짜';

  @override
  String get interviewTimeLabel => '시간';

  @override
  String get interviewDateRequired => '면접 날짜를 선택하세요.';

  @override
  String get interviewTimeRequired => '면접 시간을 선택하세요.';

  @override
  String get interviewDatePickerHelp => '면접 날짜 선택';

  @override
  String get interviewTimePickerHelp => '면접 시간 선택';

  @override
  String get reviewLabel => '면접 후기';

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
  String get interviewCreated => '면접을 추가했어요';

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
  String get similarSectionTitle => '비슷한 질문 후보';

  @override
  String similarCount(int count) {
    return '$count개';
  }

  @override
  String get similarCaption => '문장이 비슷한 다른 질문이에요. 같은 질문이 아닐 수도 있어요.';

  @override
  String similarHeadDetail(int round, String date) {
    return ' · $round차 면접 · $date';
  }

  @override
  String similarCardSemantics(
    String company,
    int round,
    String date,
    String content,
    String type,
    String category,
    int rating,
    String label,
  ) {
    return '비슷한 질문 후보. $company, $round차 면접, $date. $content. $type, $category. 자기 평가 $rating점, $label.';
  }

  @override
  String similarShowMore(int count) {
    return '후보 $count개 더 보기';
  }

  @override
  String get similarShowLess => '접기';

  @override
  String similarExpandedAnnouncement(int count) {
    return '후보 $count개를 모두 보여요';
  }

  @override
  String get similarLoadingSemantics => '비슷한 질문 후보를 불러오는 중';

  @override
  String get similarPendingTitle => '비슷한 질문을 찾고 있어요';

  @override
  String get similarPendingBody => '방금 저장한 질문은 후보가 나오기까지 잠시 걸릴 수 있어요.';

  @override
  String get similarRecheck => '다시 확인';

  @override
  String get similarEmptyTitle => '아직 비슷한 질문 후보가 없어요';

  @override
  String get similarEmptyBody => '다른 면접에서 문장이 비슷한 질문을 기록하면 여기에 보여요.';

  @override
  String get similarErrorTitle => '후보를 불러오지 못했어요';

  @override
  String get similarErrorBody => '질문 기록은 그대로 있어요.';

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
  String get repeatedEmptyTitle => '아직 기록한 질문이 없어요';

  @override
  String get repeatedEmptyBody =>
      '면접에서 받은 질문을 남기면, 여러 회사에서 나온 질문이 카테고리별로 여기에 모여요.';

  @override
  String get goToApplications => '지원 내역으로 가기';

  @override
  String repeatedEmptyFilteredTitle(String type) {
    return '$type은 아직 기록하지 않았어요';
  }

  @override
  String get repeatedEmptyPersonalityBody =>
      '자기소개, 이직 사유 같은 인성 질문을 기록하면 여기에 보여요.';

  @override
  String get repeatedEmptyJobBody => '직무 이해, 전문 지식 같은 직무 질문을 기록하면 여기에 보여요.';

  @override
  String get repeatedEmptyEtcBody => '처우·연봉, 역질문 같은 기타 질문을 기록하면 여기에 보여요.';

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

  @override
  String repeatedIntroMulti(int count) {
    return '회사 2곳 이상에서 받은 질문 · $count개 카테고리';
  }

  @override
  String repeatedIntroEverything(int count) {
    return '기록한 질문의 모든 카테고리 · $count개';
  }

  @override
  String repeatedIntroTypeMulti(String type, int count) {
    return '$type · 회사 2곳 이상 · $count개 카테고리';
  }

  @override
  String get showSingleCompanySwitch => '회사 1곳만 나온 것도 보기';

  @override
  String hiddenSingleCompanyCount(int count) {
    return '회사 1곳에서만 나온 카테고리 $count개 숨김';
  }

  @override
  String get sectionMultiCompany => '회사 2곳 이상에서 나온 카테고리';

  @override
  String get sectionSingleCompany => '회사 1곳에서만 나온 카테고리';

  @override
  String sectionCount(int count) {
    return '$count개';
  }

  @override
  String get repeatedNoMultiTitle => '아직 여러 회사에서 나온 카테고리가 없어요';

  @override
  String get repeatedNoMultiBody =>
      '지금까지 기록한 질문은 모두 회사 1곳에서만 나왔어요. 다른 회사 면접에서도 같은 카테고리의 질문을 받으면 여기에 모여요.';

  @override
  String repeatedFilteredNoMultiTitle(String type) {
    return '$type은 아직 여러 회사에서 나오지 않았어요';
  }

  @override
  String repeatedFilteredNoMultiBody(String type, int count) {
    return '회사 1곳에서만 나온 $type 카테고리가 $count개 있어요.';
  }

  @override
  String get singleRatingLabel => '내 평가';

  @override
  String repeatedCardSemanticsSingle(
    String type,
    String name,
    int companies,
    int questions,
    String average,
    String label,
    String date,
  ) {
    return '$type, $name. $companies개 회사에서 질문 $questions개. 내 평가 $average점, $label. 최근 $date.';
  }

  @override
  String singleCompanyShownAnnouncement(int count) {
    return '회사 1곳에서만 나온 카테고리 $count개를 함께 보여요';
  }

  @override
  String get singleCompanyHiddenAnnouncement => '회사 2곳 이상에서 나온 카테고리만 보여요';

  @override
  String get repeatedViewSegmentsLabel => '모아보기 기준';

  @override
  String get repeatedViewCategory => '카테고리별';

  @override
  String get repeatedViewSimilar => '비슷한 질문';

  @override
  String similarGroupsIntroMulti(int count) {
    return '회사 2곳 이상에서 받은 비슷한 질문 · $count개 묶음';
  }

  @override
  String similarGroupsIntroEverything(int count) {
    return '기록한 질문의 비슷한 질문 묶음 · $count개';
  }

  @override
  String get similarGroupsNotice => '문장이 비슷한 질문끼리 묶은 후보예요. 다른 질문이 섞여 있을 수 있어요.';

  @override
  String hiddenSingleCompanyGroupCount(int count) {
    return '회사 1곳에서만 나온 묶음 $count개 숨김';
  }

  @override
  String get sectionMultiCompanyGroups => '회사 2곳 이상에서 나온 묶음';

  @override
  String get sectionSingleCompanyGroups => '회사 1곳에서만 나온 묶음';

  @override
  String singleCompanyGroupsShownAnnouncement(int count) {
    return '회사 1곳에서만 나온 묶음 $count개를 함께 보여요';
  }

  @override
  String get singleCompanyGroupsHiddenAnnouncement => '회사 2곳 이상에서 나온 묶음만 보여요';

  @override
  String get similarGroupsEmptyTitle => '아직 비슷한 질문 묶음이 없어요';

  @override
  String get similarGroupsEmptyBody =>
      '여러 회사에서 문장이 비슷한 질문을 받으면 여기에 묶여요. 방금 기록한 질문은 반영되기까지 잠시 걸릴 수 있어요.';

  @override
  String get showByCategory => '카테고리별로 보기';

  @override
  String get similarGroupsNoMultiTitle => '아직 여러 회사에서 나온 묶음이 없어요';

  @override
  String get similarGroupsNoMultiBody =>
      '지금까지 묶인 질문은 모두 회사 1곳에서만 나왔어요. 다른 회사 면접에서도 비슷한 질문을 받으면 여기에 모여요.';

  @override
  String get similarGroupsLoadingSemantics => '비슷한 질문 묶음을 불러오는 중';

  @override
  String groupCategoryMore(String path, int count) {
    return '$path 외 $count개';
  }

  @override
  String get similarGroupSemanticsPrefix => '비슷한 질문 묶음 후보';

  @override
  String similarGroupSemanticsStats(int companies, int questions) {
    return '$companies개 회사에서 질문 $questions개';
  }

  @override
  String similarGroupSemanticsRating(String average, String label) {
    return '내 평가 평균 $average점, $label';
  }

  @override
  String similarGroupSemanticsRecent(String date) {
    return '최근 $date';
  }

  @override
  String get similarGroupTitle => '비슷한 질문 묶음';

  @override
  String get similarGroupMembersSection => '묶인 질문 · 최근 면접 순';

  @override
  String get similarGroupEmptyTitle => '이 묶음에 남은 질문이 없어요';

  @override
  String get similarGroupEmptyBody => '질문이 삭제되었거나 묶음이 다시 계산되었어요.';

  @override
  String get similarGroupNotFoundTitle => '묶음을 찾을 수 없어요';

  @override
  String get similarGroupNotFoundBody => '다시 계산되어 바뀌었을 수 있어요.';

  @override
  String similarGroupSummaryStats(int companies, int questions) {
    return '$companies개 회사, 질문 $questions개';
  }

  @override
  String similarGroupSummaryRating(String average, String label) {
    return '내 평가 평균 $average점 $label';
  }

  @override
  String groupMemberSemantics(
    String company,
    String position,
    int round,
    String date,
    String content,
    String type,
    String category,
    int rating,
    String label,
    String answer,
  ) {
    return '$company, $position, $round차 면접, $date. 질문: $content. $type, $category. 자기 평가 $rating점, $label. 답변: $answer.';
  }

  @override
  String get manageCategories => '관리';

  @override
  String get manageCategoriesSemantics => '직접 추가한 카테고리 관리';

  @override
  String get manageSheetTitle => '내 카테고리 관리';

  @override
  String manageSheetSubtitle(String type, int count) {
    return '$type · 직접 추가한 카테고리 $count개';
  }

  @override
  String builtInLockNote(String names, int count) {
    return '기본 카테고리($names 등 $count개)는 이름을 바꾸거나 삭제할 수 없어요.';
  }

  @override
  String get currentlySelectedCategory => '지금 선택한 카테고리';

  @override
  String get renameCategory => '이름 바꾸기';

  @override
  String renameCategorySemantics(String name) {
    return '‘$name’ 이름 바꾸기';
  }

  @override
  String deleteCategorySemantics(String name) {
    return '‘$name’ 삭제';
  }

  @override
  String get manageEmptyTitle => '직접 추가한 카테고리가 없어요';

  @override
  String get manageEmptyBody =>
      '질문 폼의 ‘카테고리 추가’로 만든 카테고리만 여기서 이름을 바꾸거나 삭제할 수 있어요.';

  @override
  String renameCategoryBody(String name) {
    return '‘$name’ 카테고리의 새 이름을 입력하세요.';
  }

  @override
  String get renameCategoryHelper => '이 카테고리로 기록한 질문에도 새 이름이 보여요';

  @override
  String renameCategoryDuplicate(String name) {
    return '‘$name’ 카테고리가 이미 있어요. 다른 이름을 입력하세요.';
  }

  @override
  String deleteCategoryTitle(String name) {
    return '‘$name’ 카테고리를 삭제할까요?';
  }

  @override
  String get deleteCategoryBody =>
      '삭제하면 되돌릴 수 없어요. 이 카테고리로 기록한 질문이 있으면 삭제되지 않아요.';

  @override
  String get categoryInUseTitle => '이 카테고리로 기록한 질문이 있어서 지금은 삭제할 수 없어요';

  @override
  String get categoryInUseBody =>
      '기록은 그대로 안전해요. 질문들의 카테고리를 다른 것으로 바꾸면 삭제할 수 있어요.';

  @override
  String get viewCategoryQuestions => '이 카테고리 질문 보기';

  @override
  String get categoryCannotChange => '이 카테고리는 바꿀 수 없어요';

  @override
  String get categoryAlreadyDeleted => '이미 삭제된 카테고리예요';

  @override
  String categoryRenamedAnnouncement(String name) {
    return '이름을 ‘$name’(으)로 바꿨어요';
  }

  @override
  String categoryDeletedAnnouncement(String name) {
    return '‘$name’ 카테고리를 삭제했어요';
  }

  @override
  String categoryDeletedSelectionClearedAnnouncement(String name) {
    return '‘$name’ 카테고리를 삭제했어요. 선택한 카테고리도 해제됐어요.';
  }

  @override
  String get confirm => '확인';

  @override
  String get companyNameHint => '지원한 회사 이름을 적어 주세요';

  @override
  String get companyNameTooLong => '회사명은 100자 이하로 입력하세요';

  @override
  String get positionHint => '예: 백엔드 개발자';

  @override
  String get positionTooLong => '포지션은 100자 이하로 입력하세요';

  @override
  String get sourceFieldLabel => '지원 경로 *';

  @override
  String get stageFormLabel => '현재 단계 *';

  @override
  String get stageResultInfo =>
      '결과는 ‘진행 중’으로 시작해요. 합격·불합격은 저장한 뒤 상세 화면에서 바꿀 수 있어요.';

  @override
  String get stageNameTooLong => '단계 이름은 100자 이하로 입력하세요';

  @override
  String get clearAppliedAt => '지원일 지우기';

  @override
  String get clearDeadline => '마감일 지우기';

  @override
  String get datePlaceholder => '날짜 선택';

  @override
  String get jobPostingUrlHint => 'https://';

  @override
  String get jobPostingUrlTooLong => '공고 링크는 2000자 이하로 입력하세요';

  @override
  String get memoTooLong => '메모는 1000자 이하로 입력하세요';

  @override
  String editStageLockedNotice(String result) {
    return '결과가 ‘$result’(으)로 확정되어 단계는 바꿀 수 없어요. 결과를 ‘진행 중’으로 되돌리면 지원 내역 화면에서 다시 바꿀 수 있어요.';
  }

  @override
  String stageBoxSemantics(String stage, String note) {
    return '현재 단계, $stage. $note';
  }

  @override
  String get roundFieldLabel => '면접 차수 *';

  @override
  String get roundTooSmall => '면접 차수는 1 이상이어야 합니다.';

  @override
  String roundValue(int round) {
    return '$round차';
  }

  @override
  String get decreaseRound => '차수 줄이기';

  @override
  String get increaseRound => '차수 늘리기';

  @override
  String roundSuggestionHelper(int round, String date) {
    return '지난 면접($round차 · $date) 다음 차수로 채웠어요';
  }

  @override
  String sameRoundNotice(int round, String date) {
    return '이미 $round차 면접 기록이 있어요 ($date). 그대로 저장하면 $round차 기록이 하나 더 생겨요.';
  }

  @override
  String get formatFieldLabel => '면접 형식 *';

  @override
  String get interviewedAtFieldLabel => '면접 일시 *';

  @override
  String get interviewDateSemanticsLabel => '면접 날짜';

  @override
  String get interviewTimeSemanticsLabel => '면접 시간';

  @override
  String get timePlaceholder => '선택';

  @override
  String get reviewHint => '분위기, 면접관, 아쉬웠던 점을 적어 두세요 (나중에 써도 돼요)';

  @override
  String get reviewTooLong => '면접 후기는 2000자 이하로 입력하세요.';

  @override
  String get settingsInfoSection => '정보';

  @override
  String get openSourceLicenses => '오픈소스 라이선스';

  @override
  String get appVersion => '앱 버전';

  @override
  String appVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String appVersionSemantics(String version, String build) {
    return '앱 버전 $version, 빌드 $build';
  }

  @override
  String get licensesServerModelsSection => '서버에서 사용하는 모델';

  @override
  String get licensesServerModelsBody =>
      '비슷한 질문 후보를 찾을 때 서버에서 사용해요. 앱에는 포함되어 있지 않아요.';

  @override
  String get licenseAuthorKey => '만든 이';

  @override
  String get licenseLicenseKey => '라이선스';

  @override
  String get licenseChangesKey => '변경 사항';

  @override
  String get licenseRelationKey => '관계';

  @override
  String get licenseSourceKey => '출처';

  @override
  String get koSrobertaChanges => '제작자가 배포한 int8 ONNX 버전을 수정 없이 사용';

  @override
  String get klueRobertaAuthor => 'KLUE Benchmark (Park 외, 2021)';

  @override
  String get klueRobertaRelation => 'ko-sroberta-multitask의 기반 모델';

  @override
  String get korNluDatasetsRelation =>
      '서버 모델(ko-sroberta-multitask)을 학습시키는 데 사용한 데이터셋';

  @override
  String get licensePaperKey => '논문';

  @override
  String get licenseCitationKey => '인용';

  @override
  String get viewDatasetPage => '데이터셋 페이지 보기';

  @override
  String viewDatasetPageSemantics(String dataset) {
    return '$dataset 데이터셋 페이지 보기';
  }

  @override
  String get viewModelPage => '모델 페이지 보기';

  @override
  String viewModelPageSemantics(String model) {
    return '$model 모델 페이지 보기';
  }

  @override
  String get ccBySaFullText => 'CC BY-SA 4.0 라이선스 전문';

  @override
  String get externalBrowserHint => '외부 브라우저에서 열려요';

  @override
  String get bundledOpenSource => '앱에 포함된 오픈소스';

  @override
  String get bundledOpenSourceBody =>
      'Flutter 패키지, Pretendard 글꼴, Material Icons';

  @override
  String get linkOpenFailedShort => '링크를 열지 못했어요';

  @override
  String get back => '뒤로';

  @override
  String get wordmark => 'interview-loop';

  @override
  String get login => '로그인';

  @override
  String get loginIntro => '실제 면접에서 받은 질문을 기록하고, 여러 회사에서 반복된 질문을 다시 준비해요.';

  @override
  String get emailLabel => '이메일';

  @override
  String get passwordLabel => '비밀번호';

  @override
  String get passwordConfirmationLabel => '비밀번호 확인';

  @override
  String get showPassword => '비밀번호 표시';

  @override
  String get hidePassword => '비밀번호 숨기기';

  @override
  String get showBothPasswords => '비밀번호와 비밀번호 확인 표시';

  @override
  String get hideBothPasswords => '비밀번호와 비밀번호 확인 숨기기';

  @override
  String get loggingIn => '로그인 중…';

  @override
  String get loggingInAnnouncement => '로그인 중';

  @override
  String get newHere => '처음이신가요?';

  @override
  String get signUp => '회원가입';

  @override
  String get sessionExpiredTitle => '로그인이 만료되었어요';

  @override
  String get sessionExpiredBody => '다시 로그인하면 기록을 이어서 볼 수 있어요.';

  @override
  String get storageErrorTitle => '다시 로그인해 주세요';

  @override
  String get storageErrorBody => '저장된 로그인 정보를 읽지 못했어요. 기록은 서버에 그대로 있어요.';

  @override
  String get deleteNeedsLoginBody => '탈퇴하려면 다시 로그인한 뒤 설정에서 진행해 주세요.';

  @override
  String get deleteUnconfirmedBody =>
      '탈퇴가 이미 완료되었을 수 있어요. 다시 로그인되지 않으면 탈퇴된 거예요.';

  @override
  String get wrongCredentialsTitle => '이메일 또는 비밀번호가 맞지 않아요';

  @override
  String get wrongCredentialsBody =>
      '비밀번호 재설정은 아직 지원하지 않아요. 눈 모양 버튼을 누르면 입력한 비밀번호를 확인할 수 있어요.';

  @override
  String get loginFailed => '로그인하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get loginFailedOffline => '로그인하지 못했어요. 인터넷 연결을 확인해 주세요.';

  @override
  String get accountDeletedMessage => '회원 탈퇴가 완료되었어요. 그동안 이용해 주셔서 감사해요.';

  @override
  String get emailRequired => '이메일을 입력하세요.';

  @override
  String get emailInvalid => '올바른 이메일 주소를 입력하세요.';

  @override
  String emailTooLong(int max) {
    return '이메일은 $max자 이하로 입력하세요.';
  }

  @override
  String get passwordRequired => '비밀번호를 입력하세요.';

  @override
  String get passwordLengthInvalid => '비밀번호는 8자 이상 64자 이하로 입력하세요.';

  @override
  String get passwordConfirmationRequired => '비밀번호를 한 번 더 입력하세요.';

  @override
  String get passwordMismatch => '비밀번호가 서로 달라요.';

  @override
  String get signUpEmailHelper => '로그인할 때 쓰는 주소예요. 오타가 없는지 확인해 주세요.';

  @override
  String get passwordLengthHelper => '8자 이상 64자 이하';

  @override
  String get noPasswordResetNote =>
      '비밀번호 재설정은 아직 지원하지 않아요. 잊으면 이 계정에 다시 로그인할 수 없으니 꼭 기억해 두세요.';

  @override
  String get signUpPrivacyText => '가입하기 전에 개인정보를 어떻게 다루는지 확인해 주세요.';

  @override
  String get viewPrivacyPolicy => '개인정보처리방침 보기';

  @override
  String get signUpAction => '가입하기';

  @override
  String get signingUp => '가입하는 중…';

  @override
  String get signingUpAnnouncement => '가입하는 중';

  @override
  String get haveAccount => '이미 계정이 있나요?';

  @override
  String get emailTaken => '이미 가입된 이메일이에요.';

  @override
  String get loginWithThisEmail => '이 이메일로 로그인';

  @override
  String get signUpFailed => '가입하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get signUpFailedOffline => '가입하지 못했어요. 인터넷 연결을 확인해 주세요.';

  @override
  String get signUpDone => '회원가입이 완료되었어요';

  @override
  String get settingsAccountSection => '계정';

  @override
  String get signedInAccount => '로그인한 계정';

  @override
  String accountSemantics(String email) {
    return '로그인한 계정, $email';
  }

  @override
  String get loadingAccount => '계정 정보를 불러오는 중';

  @override
  String get accountLoadFailed => '계정 정보를 불러오지 못했어요';

  @override
  String get accountLoadFailedBody => '로그아웃과 탈퇴는 그대로 할 수 있어요';

  @override
  String get logout => '로그아웃';

  @override
  String get logoutDialogTitle => '로그아웃할까요?';

  @override
  String get logoutDialogBody => '기록은 서버에 그대로 남아 있어요. 다시 로그인하면 이어서 볼 수 있어요.';

  @override
  String get privacyPolicy => '개인정보처리방침';

  @override
  String get deleteAccount => '회원 탈퇴';

  @override
  String get deleteAccountHeadline => '탈퇴하면 모든 기록이 삭제돼요';

  @override
  String get deleteAccountBody => '계정과 함께 아래 기록이 모두 지워져요.';

  @override
  String deleteAccountBodyWithEmail(String email) {
    return '$email 계정과 함께 아래 기록이 모두 지워져요.';
  }

  @override
  String get deletedApplications => '지원 내역과 면접 기록';

  @override
  String get deletedQuestions => '질문, 내 답변, 자기 평가';

  @override
  String get deletedCategories => '직접 추가한 카테고리';

  @override
  String get deletedLogin => '로그인 정보';

  @override
  String get deleteAccountIrreversible =>
      '삭제한 기록은 되돌릴 수 없어요. 다시 가입해도 이전 기록은 돌아오지 않아요.';

  @override
  String get deleteAccountAgree => '위 내용을 확인했고, 모든 기록을 삭제하는 데 동의해요';

  @override
  String get deletingAccount => '탈퇴 처리 중…';

  @override
  String get deletingAccountAnnouncement => '탈퇴 처리 중';

  @override
  String get deleteAccountFailed => '탈퇴하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get weaknessSummaryTitle => '다음 면접 전에 준비할 질문';

  @override
  String weaknessProgress(int total, int done) {
    return '$total개 중 $done개 준비 완료';
  }

  @override
  String weaknessAllPrepared(int total) {
    return '$total개 모두 준비 완료';
  }

  @override
  String get weaknessRuleNote => '자기 평가 1~2점인 질문이 자동으로 모여요.';

  @override
  String weaknessSummarySemantics(String progress) {
    return '준비 현황: $progress';
  }

  @override
  String get weaknessFilterLabel => '준비 상태';

  @override
  String weaknessFilterTodo(int count) {
    return '준비 전 $count';
  }

  @override
  String weaknessFilterDone(int count) {
    return '준비 완료 $count';
  }

  @override
  String weaknessFilterAll(int count) {
    return '전체 $count';
  }

  @override
  String get weaknessSortMostRepeated => '반복 많은 순';

  @override
  String get weaknessSortLowestRating => '평가 낮은 순';

  @override
  String get weaknessSortMostRecent => '최근 받은 순';

  @override
  String weaknessRecent(String company, int round, String date) {
    return '최근: $company · $round차 면접 · $date';
  }

  @override
  String weaknessSemanticsRating(int rating, String label) {
    return '자기 평가 $rating점 $label';
  }

  @override
  String weaknessSemanticsRecent(String company, int round, String date) {
    return '최근 $company $round차 면접 $date';
  }

  @override
  String get weaknessSemanticsOpen => '질문 기록 열기';

  @override
  String get markPrepared => '준비 완료로 표시';

  @override
  String get prepared => '준비 완료';

  @override
  String get preparedSemantics => '준비 완료됨';

  @override
  String get unprepareTapHint => '준비 전으로 되돌리기';

  @override
  String movedToPrepared(String question) {
    return '‘$question’를 준비 완료로 옮겼어요';
  }

  @override
  String movedToTodo(String question) {
    return '‘$question’를 준비 전으로 옮겼어요';
  }

  @override
  String get undo => '실행 취소';

  @override
  String get weaknessEmptyTitle => '약점 노트가 비어 있어요';

  @override
  String get weaknessEmptyBody =>
      '질문을 기록할 때 자기 평가를 1~2점으로 남기면 여기에 모여 다음 면접 준비 목록이 돼요.';

  @override
  String get weaknessAllDoneTitle => '준비할 질문을 모두 끝냈어요';

  @override
  String get weaknessAllDoneBody => '새 면접에서 1~2점을 받은 질문이 생기면 다시 여기에 추가돼요.';

  @override
  String get showPrepared => '준비 완료 목록 보기';

  @override
  String get weaknessNoPreparedTitle => '아직 준비 완료한 질문이 없어요';

  @override
  String get weaknessErrorTitle => '약점 노트를 불러오지 못했어요';

  @override
  String get weaknessLoadingSemantics => '약점 노트를 불러오는 중';
}
