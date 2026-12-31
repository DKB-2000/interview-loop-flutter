import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ko')];

  /// App title (launcher label is set separately in AndroidManifest.xml)
  ///
  /// In ko, this message translates to:
  /// **'인터뷰 루프'**
  String get appTitle;

  /// No description provided for @navApplications.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역'**
  String get navApplications;

  /// No description provided for @navRepeatedQuestions.
  ///
  /// In ko, this message translates to:
  /// **'반복 질문'**
  String get navRepeatedQuestions;

  /// No description provided for @navWeaknessNote.
  ///
  /// In ko, this message translates to:
  /// **'약점 노트'**
  String get navWeaknessNote;

  /// No description provided for @navSettings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get navSettings;

  /// No description provided for @comingSoonTitle.
  ///
  /// In ko, this message translates to:
  /// **'준비 중이에요'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In ko, this message translates to:
  /// **'이 화면은 다음 업데이트에서 추가될 예정이에요.'**
  String get comingSoonBody;

  /// No description provided for @retry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get save;

  /// Semantics label of the progress indicator inside the 저장 button
  ///
  /// In ko, this message translates to:
  /// **'저장 중'**
  String get saving;

  /// No description provided for @delete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get delete;

  /// No description provided for @networkErrorBody.
  ///
  /// In ko, this message translates to:
  /// **'인터넷 연결을 확인한 뒤 다시 시도해 주세요.'**
  String get networkErrorBody;

  /// No description provided for @openLinkFailed.
  ///
  /// In ko, this message translates to:
  /// **'링크를 열 수 없어요.'**
  String get openLinkFailed;

  /// No description provided for @sourceWanted.
  ///
  /// In ko, this message translates to:
  /// **'원티드'**
  String get sourceWanted;

  /// No description provided for @sourceSaramin.
  ///
  /// In ko, this message translates to:
  /// **'사람인'**
  String get sourceSaramin;

  /// No description provided for @sourceJobkorea.
  ///
  /// In ko, this message translates to:
  /// **'잡코리아'**
  String get sourceJobkorea;

  /// No description provided for @sourceJasoseol.
  ///
  /// In ko, this message translates to:
  /// **'자소설닷컴'**
  String get sourceJasoseol;

  /// No description provided for @sourceCompanySite.
  ///
  /// In ko, this message translates to:
  /// **'회사 홈페이지'**
  String get sourceCompanySite;

  /// No description provided for @sourceHeadhunter.
  ///
  /// In ko, this message translates to:
  /// **'헤드헌터'**
  String get sourceHeadhunter;

  /// No description provided for @sourceEtc.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get sourceEtc;

  /// No description provided for @stageInterested.
  ///
  /// In ko, this message translates to:
  /// **'관심'**
  String get stageInterested;

  /// No description provided for @stageApplied.
  ///
  /// In ko, this message translates to:
  /// **'지원 완료'**
  String get stageApplied;

  /// No description provided for @stageDocument.
  ///
  /// In ko, this message translates to:
  /// **'서류 전형'**
  String get stageDocument;

  /// No description provided for @stageTest.
  ///
  /// In ko, this message translates to:
  /// **'필기·코딩 테스트'**
  String get stageTest;

  /// No description provided for @stageAssignment.
  ///
  /// In ko, this message translates to:
  /// **'과제'**
  String get stageAssignment;

  /// No description provided for @stagePracticalInterview.
  ///
  /// In ko, this message translates to:
  /// **'실무 면접'**
  String get stagePracticalInterview;

  /// No description provided for @stageExecutiveInterview.
  ///
  /// In ko, this message translates to:
  /// **'임원 면접'**
  String get stageExecutiveInterview;

  /// No description provided for @stageInternship.
  ///
  /// In ko, this message translates to:
  /// **'인턴십'**
  String get stageInternship;

  /// No description provided for @stageOffer.
  ///
  /// In ko, this message translates to:
  /// **'처우 협의(오퍼)'**
  String get stageOffer;

  /// No description provided for @stageOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get stageOther;

  /// No description provided for @resultInProgress.
  ///
  /// In ko, this message translates to:
  /// **'진행 중'**
  String get resultInProgress;

  /// No description provided for @resultPassed.
  ///
  /// In ko, this message translates to:
  /// **'합격'**
  String get resultPassed;

  /// No description provided for @resultRejected.
  ///
  /// In ko, this message translates to:
  /// **'불합격'**
  String get resultRejected;

  /// No description provided for @resultWithdrawn.
  ///
  /// In ko, this message translates to:
  /// **'지원 철회'**
  String get resultWithdrawn;

  /// No description provided for @formatOnsite.
  ///
  /// In ko, this message translates to:
  /// **'대면'**
  String get formatOnsite;

  /// No description provided for @formatVideo.
  ///
  /// In ko, this message translates to:
  /// **'화상'**
  String get formatVideo;

  /// No description provided for @formatPhone.
  ///
  /// In ko, this message translates to:
  /// **'전화'**
  String get formatPhone;

  /// No description provided for @applicationListTitle.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역'**
  String get applicationListTitle;

  /// No description provided for @resultFilterGroupLabel.
  ///
  /// In ko, this message translates to:
  /// **'결과 필터'**
  String get resultFilterGroupLabel;

  /// No description provided for @filterAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get filterAll;

  /// No description provided for @stageFilterChip.
  ///
  /// In ko, this message translates to:
  /// **'단계: {stage}'**
  String stageFilterChip(String stage);

  /// No description provided for @stageFilterSemantics.
  ///
  /// In ko, this message translates to:
  /// **'단계 필터, 현재 {stage}'**
  String stageFilterSemantics(String stage);

  /// No description provided for @sortSemantics.
  ///
  /// In ko, this message translates to:
  /// **'정렬, 현재 {sort}'**
  String sortSemantics(String sort);

  /// Semantics onTapHint; TalkBack reads it as '두 번 탭하여 변경'
  ///
  /// In ko, this message translates to:
  /// **'변경'**
  String get changeTapHint;

  /// No description provided for @stageFilterSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'단계로 필터'**
  String get stageFilterSheetTitle;

  /// No description provided for @stageFilterSheetAll.
  ///
  /// In ko, this message translates to:
  /// **'전체 단계'**
  String get stageFilterSheetAll;

  /// No description provided for @sortSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'정렬'**
  String get sortSheetTitle;

  /// No description provided for @sortCreatedAtDesc.
  ///
  /// In ko, this message translates to:
  /// **'최근 등록순'**
  String get sortCreatedAtDesc;

  /// No description provided for @sortUpdatedAtDesc.
  ///
  /// In ko, this message translates to:
  /// **'최근 수정순'**
  String get sortUpdatedAtDesc;

  /// No description provided for @sortDeadlineAsc.
  ///
  /// In ko, this message translates to:
  /// **'마감 임박순'**
  String get sortDeadlineAsc;

  /// No description provided for @sortCompanyNameAsc.
  ///
  /// In ko, this message translates to:
  /// **'회사명순'**
  String get sortCompanyNameAsc;

  /// No description provided for @totalCount.
  ///
  /// In ko, this message translates to:
  /// **'총 {count}건'**
  String totalCount(int count);

  /// No description provided for @resetFilters.
  ///
  /// In ko, this message translates to:
  /// **'필터 초기화'**
  String get resetFilters;

  /// No description provided for @addApplication.
  ///
  /// In ko, this message translates to:
  /// **'지원 추가'**
  String get addApplication;

  /// No description provided for @deadlineToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘 마감'**
  String get deadlineToday;

  /// No description provided for @deadlineDays.
  ///
  /// In ko, this message translates to:
  /// **'마감 D-{days}'**
  String deadlineDays(int days);

  /// No description provided for @appliedOn.
  ///
  /// In ko, this message translates to:
  /// **'지원 {date}'**
  String appliedOn(String date);

  /// No description provided for @loadingMore.
  ///
  /// In ko, this message translates to:
  /// **'더 불러오는 중…'**
  String get loadingMore;

  /// No description provided for @loadMoreFailed.
  ///
  /// In ko, this message translates to:
  /// **'더 불러오지 못했어요'**
  String get loadMoreFailed;

  /// No description provided for @listLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 불러오는 중'**
  String get listLoadingSemantics;

  /// No description provided for @listEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 지원 내역이 없어요'**
  String get listEmptyTitle;

  /// No description provided for @listEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'지원한 회사를 추가하면 면접과 질문을 회사별로 기록할 수 있어요.'**
  String get listEmptyBody;

  /// No description provided for @listEmptyFilteredTitle.
  ///
  /// In ko, this message translates to:
  /// **'조건에 맞는 지원 내역이 없어요'**
  String get listEmptyFilteredTitle;

  /// No description provided for @listEmptyFilteredBody.
  ///
  /// In ko, this message translates to:
  /// **'{conditions} 조건으로 찾은 결과가 없습니다. 다른 조건을 선택해 보세요.'**
  String listEmptyFilteredBody(String conditions);

  /// No description provided for @quotedCondition.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’'**
  String quotedCondition(String name);

  /// No description provided for @listErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 불러오지 못했어요'**
  String get listErrorTitle;

  /// No description provided for @listInvalidFilterTitle.
  ///
  /// In ko, this message translates to:
  /// **'필터 조건이 올바르지 않아요'**
  String get listInvalidFilterTitle;

  /// Body for the 400 list error; the handoff gives only the title and button, so this copy is the developer's
  ///
  /// In ko, this message translates to:
  /// **'필터를 초기화한 뒤 다시 시도해 주세요.'**
  String get listInvalidFilterBody;

  /// No description provided for @applicationCardSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{company}, {position}, {result}, 단계 {stage}, {meta}'**
  String applicationCardSemantics(
    String company,
    String position,
    String result,
    String stage,
    String meta,
  );

  /// No description provided for @editApplication.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역 수정'**
  String get editApplication;

  /// No description provided for @moreActions.
  ///
  /// In ko, this message translates to:
  /// **'더보기'**
  String get moreActions;

  /// No description provided for @viewJobPosting.
  ///
  /// In ko, this message translates to:
  /// **'공고 보기'**
  String get viewJobPosting;

  /// No description provided for @resultLabel.
  ///
  /// In ko, this message translates to:
  /// **'결과'**
  String get resultLabel;

  /// No description provided for @stageLabel.
  ///
  /// In ko, this message translates to:
  /// **'단계'**
  String get stageLabel;

  /// No description provided for @changeResult.
  ///
  /// In ko, this message translates to:
  /// **'결과 변경'**
  String get changeResult;

  /// No description provided for @changeStage.
  ///
  /// In ko, this message translates to:
  /// **'단계 변경'**
  String get changeStage;

  /// No description provided for @finalSummary.
  ///
  /// In ko, this message translates to:
  /// **'{stage}에서 {result}'**
  String finalSummary(String stage, String result);

  /// No description provided for @stageLockedNotice.
  ///
  /// In ko, this message translates to:
  /// **'결과가 확정되어 단계를 바꿀 수 없어요. 결과를 ‘진행 중’으로 되돌리면 다시 바꿀 수 있어요.'**
  String get stageLockedNotice;

  /// No description provided for @appliedAtLabel.
  ///
  /// In ko, this message translates to:
  /// **'지원일'**
  String get appliedAtLabel;

  /// No description provided for @deadlineLabel.
  ///
  /// In ko, this message translates to:
  /// **'마감일'**
  String get deadlineLabel;

  /// No description provided for @memoLabel.
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get memoLabel;

  /// No description provided for @deadlineWithDays.
  ///
  /// In ko, this message translates to:
  /// **'{date} (D-{days})'**
  String deadlineWithDays(String date, int days);

  /// No description provided for @deadlineWithToday.
  ///
  /// In ko, this message translates to:
  /// **'{date} (오늘)'**
  String deadlineWithToday(String date);

  /// No description provided for @interviewSectionTitle.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록'**
  String get interviewSectionTitle;

  /// No description provided for @interviewTitle.
  ///
  /// In ko, this message translates to:
  /// **'{round}차 면접 · {format}'**
  String interviewTitle(int round, String format);

  /// No description provided for @interviewsEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 면접 기록이 없어요'**
  String get interviewsEmptyTitle;

  /// No description provided for @interviewsEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'면접을 본 뒤 차수·형식·일시와 후기를 남겨 두면 질문을 모아 볼 수 있어요.'**
  String get interviewsEmptyBody;

  /// No description provided for @interviewsErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록을 불러오지 못했어요'**
  String get interviewsErrorTitle;

  /// No description provided for @addInterview.
  ///
  /// In ko, this message translates to:
  /// **'면접 추가'**
  String get addInterview;

  /// No description provided for @interviewsLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록을 불러오는 중'**
  String get interviewsLoadingSemantics;

  /// No description provided for @detailLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 불러오는 중'**
  String get detailLoadingSemantics;

  /// No description provided for @detailNotFoundTitle.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 찾을 수 없어요'**
  String get detailNotFoundTitle;

  /// No description provided for @detailNotFoundBody.
  ///
  /// In ko, this message translates to:
  /// **'이미 삭제되었을 수 있어요.'**
  String get detailNotFoundBody;

  /// No description provided for @backToList.
  ///
  /// In ko, this message translates to:
  /// **'목록으로 돌아가기'**
  String get backToList;

  /// No description provided for @detailErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 불러오지 못했어요'**
  String get detailErrorTitle;

  /// No description provided for @resultSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'결과 변경'**
  String get resultSheetTitle;

  /// No description provided for @resultSheetNotice.
  ///
  /// In ko, this message translates to:
  /// **'합격 · 불합격 · 지원 철회로 바꾸면 단계는 더 이상 바꿀 수 없어요. 현재 단계 ‘{stage}’(으)로 기록돼요.'**
  String resultSheetNotice(String stage);

  /// No description provided for @stageSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'단계 변경'**
  String get stageSheetTitle;

  /// No description provided for @stageNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'단계 상세 이름 (선택)'**
  String get stageNameLabel;

  /// No description provided for @stageNameHelper.
  ///
  /// In ko, this message translates to:
  /// **'예: 1차 실무 면접, 라이브 코딩'**
  String get stageNameHelper;

  /// Shown inside the result/stage sheet on network failure (sheet stays open)
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 시도해 주세요.'**
  String get saveFailedInline;

  /// No description provided for @resultChanged.
  ///
  /// In ko, this message translates to:
  /// **'결과를 ‘{result}’(으)로 바꿨어요'**
  String resultChanged(String result);

  /// No description provided for @stageChanged.
  ///
  /// In ko, this message translates to:
  /// **'단계를 ‘{stage}’(으)로 바꿨어요'**
  String stageChanged(String stage);

  /// No description provided for @stageConflict.
  ///
  /// In ko, this message translates to:
  /// **'이미 결과가 확정되어 단계를 바꾸지 못했어요. 최신 정보로 새로고침했어요.'**
  String get stageConflict;

  /// No description provided for @deleteDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 삭제할까요?'**
  String get deleteDialogTitle;

  /// No description provided for @deleteDialogBody.
  ///
  /// In ko, this message translates to:
  /// **'‘{company}’ 지원 내역과 면접 기록 {count}개가 함께 삭제되며, 되돌릴 수 없어요.'**
  String deleteDialogBody(String company, int count);

  /// No description provided for @deleteDialogBodyNoInterviews.
  ///
  /// In ko, this message translates to:
  /// **'‘{company}’ 지원 내역이 삭제되며, 되돌릴 수 없어요.'**
  String deleteDialogBodyNoInterviews(String company);

  /// No description provided for @applicationDeleted.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 삭제했어요'**
  String get applicationDeleted;

  /// No description provided for @deleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'삭제하지 못했어요'**
  String get deleteFailed;

  /// No description provided for @close.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get close;

  /// Tooltip of the clear button in an optional date field
  ///
  /// In ko, this message translates to:
  /// **'{field} 지우기'**
  String clearField(String field);

  /// No description provided for @fieldTooLong.
  ///
  /// In ko, this message translates to:
  /// **'{max}자 이하로 입력해 주세요.'**
  String fieldTooLong(int max);

  /// No description provided for @fieldTooSmall.
  ///
  /// In ko, this message translates to:
  /// **'{min} 이상으로 입력해 주세요.'**
  String fieldTooSmall(int min);

  /// No description provided for @discardDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 않고 나갈까요?'**
  String get discardDialogTitle;

  /// No description provided for @discardDialogBody.
  ///
  /// In ko, this message translates to:
  /// **'입력한 내용은 저장되지 않아요.'**
  String get discardDialogBody;

  /// No description provided for @keepEditing.
  ///
  /// In ko, this message translates to:
  /// **'계속 작성'**
  String get keepEditing;

  /// No description provided for @discardAndLeave.
  ///
  /// In ko, this message translates to:
  /// **'나가기'**
  String get discardAndLeave;

  /// No description provided for @applicationCreateTitle.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역 추가'**
  String get applicationCreateTitle;

  /// No description provided for @companyNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'회사명 *'**
  String get companyNameLabel;

  /// No description provided for @companyNameRequired.
  ///
  /// In ko, this message translates to:
  /// **'회사명은 필수입니다.'**
  String get companyNameRequired;

  /// No description provided for @positionLabel.
  ///
  /// In ko, this message translates to:
  /// **'포지션 *'**
  String get positionLabel;

  /// No description provided for @positionRequired.
  ///
  /// In ko, this message translates to:
  /// **'포지션은 필수입니다.'**
  String get positionRequired;

  /// No description provided for @sourceLabel.
  ///
  /// In ko, this message translates to:
  /// **'지원 경로'**
  String get sourceLabel;

  /// No description provided for @sourceRequired.
  ///
  /// In ko, this message translates to:
  /// **'지원 경로는 필수입니다.'**
  String get sourceRequired;

  /// No description provided for @jobPostingUrlLabel.
  ///
  /// In ko, this message translates to:
  /// **'공고 링크'**
  String get jobPostingUrlLabel;

  /// No description provided for @jobPostingUrlHelper.
  ///
  /// In ko, this message translates to:
  /// **'주소만 붙여 넣으면 돼요. https://는 자동으로 붙여요'**
  String get jobPostingUrlHelper;

  /// No description provided for @jobPostingUrlInvalid.
  ///
  /// In ko, this message translates to:
  /// **'링크에 공백이 있어요. 주소를 다시 확인해 주세요.'**
  String get jobPostingUrlInvalid;

  /// No description provided for @appliedAtFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'지원일'**
  String get appliedAtFieldLabel;

  /// No description provided for @deadlineFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'마감일'**
  String get deadlineFieldLabel;

  /// No description provided for @appliedAtPickerHelp.
  ///
  /// In ko, this message translates to:
  /// **'지원일 선택'**
  String get appliedAtPickerHelp;

  /// No description provided for @deadlinePickerHelp.
  ///
  /// In ko, this message translates to:
  /// **'마감일 선택'**
  String get deadlinePickerHelp;

  /// No description provided for @stageFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'현재 단계'**
  String get stageFieldLabel;

  /// No description provided for @stageRequired.
  ///
  /// In ko, this message translates to:
  /// **'단계는 필수입니다.'**
  String get stageRequired;

  /// No description provided for @memoFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get memoFieldLabel;

  /// No description provided for @editStageNotice.
  ///
  /// In ko, this message translates to:
  /// **'단계는 지원 내역 화면의 ‘단계 변경’에서 바꿀 수 있어요.'**
  String get editStageNotice;

  /// No description provided for @applicationCreated.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역을 추가했어요'**
  String get applicationCreated;

  /// No description provided for @interviewEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'면접 수정'**
  String get interviewEditTitle;

  /// No description provided for @roundLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 차수'**
  String get roundLabel;

  /// No description provided for @roundSuffix.
  ///
  /// In ko, this message translates to:
  /// **'차'**
  String get roundSuffix;

  /// No description provided for @roundRequired.
  ///
  /// In ko, this message translates to:
  /// **'면접 차수는 필수입니다.'**
  String get roundRequired;

  /// No description provided for @formatLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 형식'**
  String get formatLabel;

  /// No description provided for @formatRequired.
  ///
  /// In ko, this message translates to:
  /// **'면접 형식은 필수입니다.'**
  String get formatRequired;

  /// No description provided for @interviewDateLabel.
  ///
  /// In ko, this message translates to:
  /// **'날짜'**
  String get interviewDateLabel;

  /// No description provided for @interviewTimeLabel.
  ///
  /// In ko, this message translates to:
  /// **'시간'**
  String get interviewTimeLabel;

  /// No description provided for @interviewDateRequired.
  ///
  /// In ko, this message translates to:
  /// **'면접 날짜를 선택하세요.'**
  String get interviewDateRequired;

  /// No description provided for @interviewTimeRequired.
  ///
  /// In ko, this message translates to:
  /// **'면접 시간을 선택하세요.'**
  String get interviewTimeRequired;

  /// No description provided for @interviewDatePickerHelp.
  ///
  /// In ko, this message translates to:
  /// **'면접 날짜 선택'**
  String get interviewDatePickerHelp;

  /// No description provided for @interviewTimePickerHelp.
  ///
  /// In ko, this message translates to:
  /// **'면접 시간 선택'**
  String get interviewTimePickerHelp;

  /// No description provided for @reviewLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 후기'**
  String get reviewLabel;

  /// No description provided for @deleteInterview.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록 삭제'**
  String get deleteInterview;

  /// No description provided for @deleteInterviewDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록을 삭제할까요?'**
  String get deleteInterviewDialogTitle;

  /// No description provided for @deleteInterviewDialogBody.
  ///
  /// In ko, this message translates to:
  /// **'‘{round}차 면접’ 기록과 이 면접의 질문 기록이 함께 삭제되며, 되돌릴 수 없어요.'**
  String deleteInterviewDialogBody(int round);

  /// No description provided for @deleteFailedInline.
  ///
  /// In ko, this message translates to:
  /// **'삭제하지 못했어요. 다시 시도해 주세요.'**
  String get deleteFailedInline;

  /// No description provided for @interviewCreated.
  ///
  /// In ko, this message translates to:
  /// **'면접을 추가했어요'**
  String get interviewCreated;

  /// No description provided for @interviewDeleted.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록을 삭제했어요'**
  String get interviewDeleted;

  /// No description provided for @interviewMissing.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록을 찾을 수 없어요. 최신 정보로 새로고침했어요.'**
  String get interviewMissing;

  /// No description provided for @questionTypePersonality.
  ///
  /// In ko, this message translates to:
  /// **'인성 질문'**
  String get questionTypePersonality;

  /// No description provided for @questionTypeJob.
  ///
  /// In ko, this message translates to:
  /// **'직무 질문'**
  String get questionTypeJob;

  /// No description provided for @questionTypeEtc.
  ///
  /// In ko, this message translates to:
  /// **'기타 질문'**
  String get questionTypeEtc;

  /// No description provided for @questionTypeShortPersonality.
  ///
  /// In ko, this message translates to:
  /// **'인성'**
  String get questionTypeShortPersonality;

  /// No description provided for @questionTypeShortJob.
  ///
  /// In ko, this message translates to:
  /// **'직무'**
  String get questionTypeShortJob;

  /// No description provided for @questionTypeShortEtc.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get questionTypeShortEtc;

  /// No description provided for @rating1.
  ///
  /// In ko, this message translates to:
  /// **'매우 불만족'**
  String get rating1;

  /// No description provided for @rating2.
  ///
  /// In ko, this message translates to:
  /// **'불만족'**
  String get rating2;

  /// No description provided for @rating3.
  ///
  /// In ko, this message translates to:
  /// **'보통'**
  String get rating3;

  /// No description provided for @rating4.
  ///
  /// In ko, this message translates to:
  /// **'만족'**
  String get rating4;

  /// No description provided for @rating5.
  ///
  /// In ko, this message translates to:
  /// **'매우 만족'**
  String get rating5;

  /// No description provided for @ratingBadge.
  ///
  /// In ko, this message translates to:
  /// **'{value} · {label}'**
  String ratingBadge(String value, String label);

  /// No description provided for @ratingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{value}점, {label}'**
  String ratingSemantics(String value, String label);

  /// No description provided for @categoryPath.
  ///
  /// In ko, this message translates to:
  /// **'{type} › {name}'**
  String categoryPath(String type, String name);

  /// No description provided for @roundTitle.
  ///
  /// In ko, this message translates to:
  /// **'{round}차 면접'**
  String roundTitle(int round);

  /// No description provided for @goBack.
  ///
  /// In ko, this message translates to:
  /// **'돌아가기'**
  String get goBack;

  /// No description provided for @companyCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개 회사'**
  String companyCount(int count);

  /// No description provided for @questionCount.
  ///
  /// In ko, this message translates to:
  /// **'질문 {count}개'**
  String questionCount(int count);

  /// No description provided for @averageRatingLabel.
  ///
  /// In ko, this message translates to:
  /// **'내 평가 평균'**
  String get averageRatingLabel;

  /// No description provided for @savedSnack.
  ///
  /// In ko, this message translates to:
  /// **'저장했어요'**
  String get savedSnack;

  /// No description provided for @editInterview.
  ///
  /// In ko, this message translates to:
  /// **'면접 수정'**
  String get editInterview;

  /// No description provided for @interviewMeta.
  ///
  /// In ko, this message translates to:
  /// **'{format} · {dateTime}'**
  String interviewMeta(String format, String dateTime);

  /// No description provided for @interviewHeaderSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{company} {position}, {round}차 면접, {format}, {dateTime}'**
  String interviewHeaderSemantics(
    String company,
    String position,
    int round,
    String format,
    String dateTime,
  );

  /// No description provided for @interviewHeaderSemanticsNoCompany.
  ///
  /// In ko, this message translates to:
  /// **'{round}차 면접, {format}, {dateTime}'**
  String interviewHeaderSemanticsNoCompany(
    int round,
    String format,
    String dateTime,
  );

  /// No description provided for @reviewSectionTitle.
  ///
  /// In ko, this message translates to:
  /// **'면접 후기'**
  String get reviewSectionTitle;

  /// No description provided for @reviewEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 후기를 적지 않았어요'**
  String get reviewEmpty;

  /// No description provided for @writeReview.
  ///
  /// In ko, this message translates to:
  /// **'후기 쓰기'**
  String get writeReview;

  /// No description provided for @showMore.
  ///
  /// In ko, this message translates to:
  /// **'더 보기'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In ko, this message translates to:
  /// **'접기'**
  String get showLess;

  /// No description provided for @showMoreReviewSemantics.
  ///
  /// In ko, this message translates to:
  /// **'면접 후기 더 보기'**
  String get showMoreReviewSemantics;

  /// No description provided for @showLessReviewSemantics.
  ///
  /// In ko, this message translates to:
  /// **'면접 후기 접기'**
  String get showLessReviewSemantics;

  /// No description provided for @questionsSectionTitle.
  ///
  /// In ko, this message translates to:
  /// **'받은 질문'**
  String get questionsSectionTitle;

  /// No description provided for @noAnswer.
  ///
  /// In ko, this message translates to:
  /// **'답변 없음'**
  String get noAnswer;

  /// No description provided for @questionCardSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{type} {name}. {content}. 자기 평가 {rating}점, {label}.'**
  String questionCardSemantics(
    String type,
    String name,
    String content,
    int rating,
    String label,
  );

  /// No description provided for @noAnswerSentence.
  ///
  /// In ko, this message translates to:
  /// **'답변 없음.'**
  String get noAnswerSentence;

  /// No description provided for @questionsEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 기록한 질문이 없어요'**
  String get questionsEmptyTitle;

  /// No description provided for @questionsEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'기억이 생생할 때 받은 질문과 내 답변을 남겨 두면, 다른 회사에서 같은 종류의 질문이 나왔을 때 모아 볼 수 있어요.'**
  String get questionsEmptyBody;

  /// No description provided for @questionsErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'질문을 불러오지 못했어요'**
  String get questionsErrorTitle;

  /// No description provided for @questionsLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'질문을 불러오는 중'**
  String get questionsLoadingSemantics;

  /// No description provided for @addQuestion.
  ///
  /// In ko, this message translates to:
  /// **'질문 추가'**
  String get addQuestion;

  /// No description provided for @questionCreated.
  ///
  /// In ko, this message translates to:
  /// **'질문을 저장했어요'**
  String get questionCreated;

  /// No description provided for @interviewNotFoundTitle.
  ///
  /// In ko, this message translates to:
  /// **'면접 기록을 찾을 수 없어요'**
  String get interviewNotFoundTitle;

  /// No description provided for @deleteInterviewWithQuestionsBody.
  ///
  /// In ko, this message translates to:
  /// **'‘{company}’ {round}차 면접 기록과 받은 질문 {count}개가 함께 삭제되며, 되돌릴 수 없어요.'**
  String deleteInterviewWithQuestionsBody(String company, int round, int count);

  /// No description provided for @deleteInterviewNoQuestionsBody.
  ///
  /// In ko, this message translates to:
  /// **'‘{company}’ {round}차 면접 기록이 삭제되며, 되돌릴 수 없어요.'**
  String deleteInterviewNoQuestionsBody(String company, int round);

  /// No description provided for @questionDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'질문 기록'**
  String get questionDetailTitle;

  /// No description provided for @editQuestion.
  ///
  /// In ko, this message translates to:
  /// **'질문 수정'**
  String get editQuestion;

  /// No description provided for @categoryChipSemantics.
  ///
  /// In ko, this message translates to:
  /// **'카테고리: {type}, {name}'**
  String categoryChipSemantics(String type, String name);

  /// No description provided for @selfRatingLabel.
  ///
  /// In ko, this message translates to:
  /// **'자기 평가'**
  String get selfRatingLabel;

  /// No description provided for @myAnswerLabel.
  ///
  /// In ko, this message translates to:
  /// **'내 답변'**
  String get myAnswerLabel;

  /// No description provided for @answerEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 답변을 적지 않았어요'**
  String get answerEmpty;

  /// No description provided for @writeAnswer.
  ///
  /// In ko, this message translates to:
  /// **'답변 쓰기'**
  String get writeAnswer;

  /// No description provided for @categoryLinkTitle.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 질문 모아보기'**
  String categoryLinkTitle(String name);

  /// No description provided for @categoryLinkBody.
  ///
  /// In ko, this message translates to:
  /// **'다른 회사 {count}곳에서도 이 카테고리 질문을 받았어요'**
  String categoryLinkBody(int count);

  /// No description provided for @categoryLinkSemanticsSuffix.
  ///
  /// In ko, this message translates to:
  /// **'자세히 보기'**
  String get categoryLinkSemanticsSuffix;

  /// Header of 09's similar-question section (handoff 16 A). Candidates, never '같은 질문' or 'AI'
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 후보'**
  String get similarSectionTitle;

  /// No description provided for @similarCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개'**
  String similarCount(int count);

  /// No description provided for @similarCaption.
  ///
  /// In ko, this message translates to:
  /// **'문장이 비슷한 다른 질문이에요. 같은 질문이 아닐 수도 있어요.'**
  String get similarCaption;

  /// Secondary part of a candidate's head line, after the company name
  ///
  /// In ko, this message translates to:
  /// **' · {round}차 면접 · {date}'**
  String similarHeadDetail(int round, String date);

  /// No description provided for @similarCardSemantics.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 후보. {company}, {round}차 면접, {date}. {content}. {type}, {category}. 자기 평가 {rating}점, {label}.'**
  String similarCardSemantics(
    String company,
    int round,
    String date,
    String content,
    String type,
    String category,
    int rating,
    String label,
  );

  /// No description provided for @similarShowMore.
  ///
  /// In ko, this message translates to:
  /// **'후보 {count}개 더 보기'**
  String similarShowMore(int count);

  /// No description provided for @similarShowLess.
  ///
  /// In ko, this message translates to:
  /// **'접기'**
  String get similarShowLess;

  /// No description provided for @similarExpandedAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'후보 {count}개를 모두 보여요'**
  String similarExpandedAnnouncement(int count);

  /// No description provided for @similarLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 후보를 불러오는 중'**
  String get similarLoadingSemantics;

  /// No description provided for @similarPendingTitle.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문을 찾고 있어요'**
  String get similarPendingTitle;

  /// No description provided for @similarPendingBody.
  ///
  /// In ko, this message translates to:
  /// **'방금 저장한 질문은 후보가 나오기까지 잠시 걸릴 수 있어요.'**
  String get similarPendingBody;

  /// No description provided for @similarRecheck.
  ///
  /// In ko, this message translates to:
  /// **'다시 확인'**
  String get similarRecheck;

  /// No description provided for @similarEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 비슷한 질문 후보가 없어요'**
  String get similarEmptyTitle;

  /// No description provided for @similarEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'다른 면접에서 문장이 비슷한 질문을 기록하면 여기에 보여요.'**
  String get similarEmptyBody;

  /// No description provided for @similarErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'후보를 불러오지 못했어요'**
  String get similarErrorTitle;

  /// No description provided for @similarErrorBody.
  ///
  /// In ko, this message translates to:
  /// **'질문 기록은 그대로 있어요.'**
  String get similarErrorBody;

  /// No description provided for @previousQuestion.
  ///
  /// In ko, this message translates to:
  /// **'이전 질문'**
  String get previousQuestion;

  /// No description provided for @nextQuestion.
  ///
  /// In ko, this message translates to:
  /// **'다음 질문'**
  String get nextQuestion;

  /// No description provided for @pagerPosition.
  ///
  /// In ko, this message translates to:
  /// **'{index} / {total}'**
  String pagerPosition(int index, int total);

  /// No description provided for @pagerSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{total}개 중 {index}번째 질문'**
  String pagerSemantics(int index, int total);

  /// No description provided for @deleteQuestionDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 질문을 삭제할까요?'**
  String get deleteQuestionDialogTitle;

  /// No description provided for @deleteQuestionDialogBody.
  ///
  /// In ko, this message translates to:
  /// **'답변과 자기 평가도 함께 삭제되고, 반복 질문 집계에서도 빠져요. 되돌릴 수 없어요.'**
  String get deleteQuestionDialogBody;

  /// No description provided for @questionDeleted.
  ///
  /// In ko, this message translates to:
  /// **'질문을 삭제했어요'**
  String get questionDeleted;

  /// No description provided for @questionNotFoundTitle.
  ///
  /// In ko, this message translates to:
  /// **'질문을 찾을 수 없어요'**
  String get questionNotFoundTitle;

  /// No description provided for @questionFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'질문 *'**
  String get questionFieldLabel;

  /// No description provided for @questionFieldHint.
  ///
  /// In ko, this message translates to:
  /// **'받은 질문을 적어 주세요'**
  String get questionFieldHint;

  /// No description provided for @charCounter.
  ///
  /// In ko, this message translates to:
  /// **'{count} / {max}'**
  String charCounter(int count, int max);

  /// No description provided for @charCounterSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{max}자 중 {count}자'**
  String charCounterSemantics(int count, int max);

  /// No description provided for @categoryFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'카테고리 *'**
  String get categoryFieldLabel;

  /// No description provided for @notSelected.
  ///
  /// In ko, this message translates to:
  /// **'선택 안 함'**
  String get notSelected;

  /// No description provided for @majorTypeGroupLabel.
  ///
  /// In ko, this message translates to:
  /// **'대분류'**
  String get majorTypeGroupLabel;

  /// No description provided for @categoryTypeHint.
  ///
  /// In ko, this message translates to:
  /// **'대분류를 고르면 세부 카테고리가 나와요.'**
  String get categoryTypeHint;

  /// No description provided for @customCategoriesCaption.
  ///
  /// In ko, this message translates to:
  /// **'직접 추가한 카테고리'**
  String get customCategoriesCaption;

  /// No description provided for @addCategory.
  ///
  /// In ko, this message translates to:
  /// **'카테고리 추가'**
  String get addCategory;

  /// No description provided for @categoryGroupSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{type} 카테고리'**
  String categoryGroupSemantics(String type);

  /// No description provided for @answerFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'내 답변'**
  String get answerFieldLabel;

  /// No description provided for @answerFieldHint.
  ///
  /// In ko, this message translates to:
  /// **'기억나는 만큼 적어 두세요 (나중에 써도 돼요)'**
  String get answerFieldHint;

  /// No description provided for @answerFieldHelper.
  ///
  /// In ko, this message translates to:
  /// **'면접에서 실제로 한 답변'**
  String get answerFieldHelper;

  /// No description provided for @ratingFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'자기 평가 *'**
  String get ratingFieldLabel;

  /// No description provided for @ratingScaleMin.
  ///
  /// In ko, this message translates to:
  /// **'1 매우 불만족'**
  String get ratingScaleMin;

  /// No description provided for @ratingScaleMax.
  ///
  /// In ko, this message translates to:
  /// **'5 매우 만족'**
  String get ratingScaleMax;

  /// No description provided for @requiredHint.
  ///
  /// In ko, this message translates to:
  /// **'필수'**
  String get requiredHint;

  /// No description provided for @questionContentRequired.
  ///
  /// In ko, this message translates to:
  /// **'질문을 입력하세요.'**
  String get questionContentRequired;

  /// No description provided for @questionContentTooLong.
  ///
  /// In ko, this message translates to:
  /// **'질문은 500자 이하로 입력하세요.'**
  String get questionContentTooLong;

  /// No description provided for @categoryRequired.
  ///
  /// In ko, this message translates to:
  /// **'카테고리를 선택하세요.'**
  String get categoryRequired;

  /// No description provided for @answerTooLong.
  ///
  /// In ko, this message translates to:
  /// **'답변은 3000자 이하로 입력하세요.'**
  String get answerTooLong;

  /// No description provided for @ratingRequired.
  ///
  /// In ko, this message translates to:
  /// **'자기 평가를 선택하세요.'**
  String get ratingRequired;

  /// No description provided for @categoryNameRequired.
  ///
  /// In ko, this message translates to:
  /// **'카테고리 이름을 입력하세요.'**
  String get categoryNameRequired;

  /// No description provided for @categoryNameTooLong.
  ///
  /// In ko, this message translates to:
  /// **'카테고리 이름은 30자 이하로 입력하세요.'**
  String get categoryNameTooLong;

  /// No description provided for @categoryGone.
  ///
  /// In ko, this message translates to:
  /// **'선택한 카테고리가 없어졌어요. 다시 선택해 주세요.'**
  String get categoryGone;

  /// No description provided for @invalidFieldsSnack.
  ///
  /// In ko, this message translates to:
  /// **'확인이 필요한 항목이 {count}개 있어요.'**
  String invalidFieldsSnack(int count);

  /// No description provided for @saveFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요'**
  String get saveFailed;

  /// No description provided for @interviewGone.
  ///
  /// In ko, this message translates to:
  /// **'이미 삭제된 면접이에요'**
  String get interviewGone;

  /// No description provided for @questionGone.
  ///
  /// In ko, this message translates to:
  /// **'이미 삭제된 질문이에요'**
  String get questionGone;

  /// No description provided for @categoriesLoadError.
  ///
  /// In ko, this message translates to:
  /// **'카테고리를 불러오지 못했어요'**
  String get categoriesLoadError;

  /// No description provided for @categoriesLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'카테고리를 불러오는 중'**
  String get categoriesLoadingSemantics;

  /// No description provided for @addCategoryDialogBody.
  ///
  /// In ko, this message translates to:
  /// **'‘{type}’ 아래에 새 카테고리를 만들어요.'**
  String addCategoryDialogBody(String type);

  /// No description provided for @categoryNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'카테고리 이름'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHelper.
  ///
  /// In ko, this message translates to:
  /// **'추가하면 바로 선택돼요'**
  String get categoryNameHelper;

  /// No description provided for @add.
  ///
  /// In ko, this message translates to:
  /// **'추가'**
  String get add;

  /// No description provided for @categoryDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리가 이미 있어요.'**
  String categoryDuplicate(String name);

  /// No description provided for @selectExistingCategory.
  ///
  /// In ko, this message translates to:
  /// **'기존 카테고리 선택'**
  String get selectExistingCategory;

  /// Network/5xx inside the add-category dialog; the handoff gives no copy, so this is the developer's
  ///
  /// In ko, this message translates to:
  /// **'카테고리를 추가하지 못했어요. 다시 시도해 주세요.'**
  String get addCategoryFailed;

  /// No description provided for @categoryAddedAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리를 추가하고 선택했어요'**
  String categoryAddedAnnouncement(String name);

  /// No description provided for @questionDiscardCreateTitle.
  ///
  /// In ko, this message translates to:
  /// **'작성한 내용을 버릴까요?'**
  String get questionDiscardCreateTitle;

  /// No description provided for @questionDiscardEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'수정한 내용을 버릴까요?'**
  String get questionDiscardEditTitle;

  /// No description provided for @questionDiscardBody.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 않은 내용은 사라져요.'**
  String get questionDiscardBody;

  /// No description provided for @keepModifying.
  ///
  /// In ko, this message translates to:
  /// **'계속 수정'**
  String get keepModifying;

  /// No description provided for @discard.
  ///
  /// In ko, this message translates to:
  /// **'버리기'**
  String get discard;

  /// No description provided for @repeatedIntroType.
  ///
  /// In ko, this message translates to:
  /// **'{type} · {count}개 카테고리'**
  String repeatedIntroType(String type, int count);

  /// No description provided for @typeFilterGroupLabel.
  ///
  /// In ko, this message translates to:
  /// **'대분류 필터'**
  String get typeFilterGroupLabel;

  /// No description provided for @questionCountRecent.
  ///
  /// In ko, this message translates to:
  /// **'질문 {count}개 · 최근 {date}'**
  String questionCountRecent(int count, String date);

  /// No description provided for @repeatedCardSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{type}, {name}. {companies}개 회사에서 질문 {questions}개. 내 평가 평균 {average}점, {label}. 최근 {date}.'**
  String repeatedCardSemantics(
    String type,
    String name,
    int companies,
    int questions,
    String average,
    String label,
    String date,
  );

  /// No description provided for @repeatedEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 기록한 질문이 없어요'**
  String get repeatedEmptyTitle;

  /// No description provided for @repeatedEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'면접에서 받은 질문을 남기면, 여러 회사에서 나온 질문이 카테고리별로 여기에 모여요.'**
  String get repeatedEmptyBody;

  /// No description provided for @goToApplications.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역으로 가기'**
  String get goToApplications;

  /// No description provided for @repeatedEmptyFilteredTitle.
  ///
  /// In ko, this message translates to:
  /// **'{type}은 아직 기록하지 않았어요'**
  String repeatedEmptyFilteredTitle(String type);

  /// No description provided for @repeatedEmptyPersonalityBody.
  ///
  /// In ko, this message translates to:
  /// **'자기소개, 이직 사유 같은 인성 질문을 기록하면 여기에 보여요.'**
  String get repeatedEmptyPersonalityBody;

  /// No description provided for @repeatedEmptyJobBody.
  ///
  /// In ko, this message translates to:
  /// **'직무 이해, 전문 지식 같은 직무 질문을 기록하면 여기에 보여요.'**
  String get repeatedEmptyJobBody;

  /// No description provided for @repeatedEmptyEtcBody.
  ///
  /// In ko, this message translates to:
  /// **'처우·연봉, 역질문 같은 기타 질문을 기록하면 여기에 보여요.'**
  String get repeatedEmptyEtcBody;

  /// No description provided for @showAll.
  ///
  /// In ko, this message translates to:
  /// **'전체 보기'**
  String get showAll;

  /// No description provided for @repeatedErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'반복 질문을 불러오지 못했어요'**
  String get repeatedErrorTitle;

  /// No description provided for @repeatedLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'반복 질문을 불러오는 중'**
  String get repeatedLoadingSemantics;

  /// No description provided for @categoryTypeLine.
  ///
  /// In ko, this message translates to:
  /// **'{type} 카테고리'**
  String categoryTypeLine(String type);

  /// No description provided for @categoryQuestionsSection.
  ///
  /// In ko, this message translates to:
  /// **'받은 질문 · 최근 면접 순'**
  String get categoryQuestionsSection;

  /// No description provided for @answerNotWritten.
  ///
  /// In ko, this message translates to:
  /// **'답변을 적지 않았어요'**
  String get answerNotWritten;

  /// No description provided for @roundDateLine.
  ///
  /// In ko, this message translates to:
  /// **'{round}차 면접 · {date}'**
  String roundDateLine(int round, String date);

  /// No description provided for @categoryQuestionSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{company}, {position}, {round}차 면접, {date}. 질문: {content}. 자기 평가 {rating}점, {label}. 답변: {answer}.'**
  String categoryQuestionSemantics(
    String company,
    String position,
    int round,
    String date,
    String content,
    int rating,
    String label,
    String answer,
  );

  /// No description provided for @categorySummarySemantics.
  ///
  /// In ko, this message translates to:
  /// **'{type} 카테고리, {companies}개 회사, 질문 {questions}개, 내 평가 평균 {average}점 {label}'**
  String categorySummarySemantics(
    String type,
    int companies,
    int questions,
    String average,
    String label,
  );

  /// No description provided for @categoryEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 카테고리에 남은 질문이 없어요'**
  String get categoryEmptyTitle;

  /// No description provided for @categoryEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'질문이 삭제되었거나 다른 카테고리로 옮겨졌어요.'**
  String get categoryEmptyBody;

  /// No description provided for @backToRepeated.
  ///
  /// In ko, this message translates to:
  /// **'반복 질문 목록으로'**
  String get backToRepeated;

  /// No description provided for @categoryNotFoundTitle.
  ///
  /// In ko, this message translates to:
  /// **'카테고리를 찾을 수 없어요'**
  String get categoryNotFoundTitle;

  /// No description provided for @repeatedIntroMulti.
  ///
  /// In ko, this message translates to:
  /// **'회사 2곳 이상에서 받은 질문 · {count}개 카테고리'**
  String repeatedIntroMulti(int count);

  /// No description provided for @repeatedIntroEverything.
  ///
  /// In ko, this message translates to:
  /// **'기록한 질문의 모든 카테고리 · {count}개'**
  String repeatedIntroEverything(int count);

  /// No description provided for @repeatedIntroTypeMulti.
  ///
  /// In ko, this message translates to:
  /// **'{type} · 회사 2곳 이상 · {count}개 카테고리'**
  String repeatedIntroTypeMulti(String type, int count);

  /// No description provided for @showSingleCompanySwitch.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳만 나온 것도 보기'**
  String get showSingleCompanySwitch;

  /// No description provided for @hiddenSingleCompanyCount.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 카테고리 {count}개 숨김'**
  String hiddenSingleCompanyCount(int count);

  /// No description provided for @sectionMultiCompany.
  ///
  /// In ko, this message translates to:
  /// **'회사 2곳 이상에서 나온 카테고리'**
  String get sectionMultiCompany;

  /// No description provided for @sectionSingleCompany.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 카테고리'**
  String get sectionSingleCompany;

  /// No description provided for @sectionCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개'**
  String sectionCount(int count);

  /// No description provided for @repeatedNoMultiTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 여러 회사에서 나온 카테고리가 없어요'**
  String get repeatedNoMultiTitle;

  /// No description provided for @repeatedNoMultiBody.
  ///
  /// In ko, this message translates to:
  /// **'지금까지 기록한 질문은 모두 회사 1곳에서만 나왔어요. 다른 회사 면접에서도 같은 카테고리의 질문을 받으면 여기에 모여요.'**
  String get repeatedNoMultiBody;

  /// No description provided for @repeatedFilteredNoMultiTitle.
  ///
  /// In ko, this message translates to:
  /// **'{type}은 아직 여러 회사에서 나오지 않았어요'**
  String repeatedFilteredNoMultiTitle(String type);

  /// No description provided for @repeatedFilteredNoMultiBody.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 {type} 카테고리가 {count}개 있어요.'**
  String repeatedFilteredNoMultiBody(String type, int count);

  /// No description provided for @singleRatingLabel.
  ///
  /// In ko, this message translates to:
  /// **'내 평가'**
  String get singleRatingLabel;

  /// No description provided for @repeatedCardSemanticsSingle.
  ///
  /// In ko, this message translates to:
  /// **'{type}, {name}. {companies}개 회사에서 질문 {questions}개. 내 평가 {average}점, {label}. 최근 {date}.'**
  String repeatedCardSemanticsSingle(
    String type,
    String name,
    int companies,
    int questions,
    String average,
    String label,
    String date,
  );

  /// No description provided for @singleCompanyShownAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 카테고리 {count}개를 함께 보여요'**
  String singleCompanyShownAnnouncement(int count);

  /// No description provided for @singleCompanyHiddenAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'회사 2곳 이상에서 나온 카테고리만 보여요'**
  String get singleCompanyHiddenAnnouncement;

  /// Semantics label of 11's SegmentedButton (handoff 16 B)
  ///
  /// In ko, this message translates to:
  /// **'모아보기 기준'**
  String get repeatedViewSegmentsLabel;

  /// No description provided for @repeatedViewCategory.
  ///
  /// In ko, this message translates to:
  /// **'카테고리별'**
  String get repeatedViewCategory;

  /// No description provided for @repeatedViewSimilar.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문'**
  String get repeatedViewSimilar;

  /// No description provided for @similarGroupsIntroMulti.
  ///
  /// In ko, this message translates to:
  /// **'회사 2곳 이상에서 받은 비슷한 질문 · {count}개 묶음'**
  String similarGroupsIntroMulti(int count);

  /// No description provided for @similarGroupsIntroEverything.
  ///
  /// In ko, this message translates to:
  /// **'기록한 질문의 비슷한 질문 묶음 · {count}개'**
  String similarGroupsIntroEverything(int count);

  /// No description provided for @similarGroupsNotice.
  ///
  /// In ko, this message translates to:
  /// **'문장이 비슷한 질문끼리 묶은 후보예요. 다른 질문이 섞여 있을 수 있어요.'**
  String get similarGroupsNotice;

  /// No description provided for @hiddenSingleCompanyGroupCount.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 묶음 {count}개 숨김'**
  String hiddenSingleCompanyGroupCount(int count);

  /// No description provided for @sectionMultiCompanyGroups.
  ///
  /// In ko, this message translates to:
  /// **'회사 2곳 이상에서 나온 묶음'**
  String get sectionMultiCompanyGroups;

  /// No description provided for @sectionSingleCompanyGroups.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 묶음'**
  String get sectionSingleCompanyGroups;

  /// No description provided for @singleCompanyGroupsShownAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'회사 1곳에서만 나온 묶음 {count}개를 함께 보여요'**
  String singleCompanyGroupsShownAnnouncement(int count);

  /// No description provided for @singleCompanyGroupsHiddenAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'회사 2곳 이상에서 나온 묶음만 보여요'**
  String get singleCompanyGroupsHiddenAnnouncement;

  /// No description provided for @similarGroupsEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 비슷한 질문 묶음이 없어요'**
  String get similarGroupsEmptyTitle;

  /// No description provided for @similarGroupsEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'여러 회사에서 문장이 비슷한 질문을 받으면 여기에 묶여요. 방금 기록한 질문은 반영되기까지 잠시 걸릴 수 있어요.'**
  String get similarGroupsEmptyBody;

  /// No description provided for @showByCategory.
  ///
  /// In ko, this message translates to:
  /// **'카테고리별로 보기'**
  String get showByCategory;

  /// 11's 'nothing at 2+ companies' pattern with 묶음 wording; the handoff gives no exact copy
  ///
  /// In ko, this message translates to:
  /// **'아직 여러 회사에서 나온 묶음이 없어요'**
  String get similarGroupsNoMultiTitle;

  /// No description provided for @similarGroupsNoMultiBody.
  ///
  /// In ko, this message translates to:
  /// **'지금까지 묶인 질문은 모두 회사 1곳에서만 나왔어요. 다른 회사 면접에서도 비슷한 질문을 받으면 여기에 모여요.'**
  String get similarGroupsNoMultiBody;

  /// No description provided for @similarGroupsLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 묶음을 불러오는 중'**
  String get similarGroupsLoadingSemantics;

  /// No description provided for @groupCategoryMore.
  ///
  /// In ko, this message translates to:
  /// **'{path} 외 {count}개'**
  String groupCategoryMore(String path, int count);

  /// No description provided for @similarGroupSemanticsPrefix.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 묶음 후보'**
  String get similarGroupSemanticsPrefix;

  /// No description provided for @similarGroupSemanticsStats.
  ///
  /// In ko, this message translates to:
  /// **'{companies}개 회사에서 질문 {questions}개'**
  String similarGroupSemanticsStats(int companies, int questions);

  /// No description provided for @similarGroupSemanticsRating.
  ///
  /// In ko, this message translates to:
  /// **'내 평가 평균 {average}점, {label}'**
  String similarGroupSemanticsRating(String average, String label);

  /// No description provided for @similarGroupSemanticsRecent.
  ///
  /// In ko, this message translates to:
  /// **'최근 {date}'**
  String similarGroupSemanticsRecent(String date);

  /// No description provided for @similarGroupTitle.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 묶음'**
  String get similarGroupTitle;

  /// No description provided for @similarGroupMembersSection.
  ///
  /// In ko, this message translates to:
  /// **'묶인 질문 · 최근 면접 순'**
  String get similarGroupMembersSection;

  /// No description provided for @similarGroupEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 묶음에 남은 질문이 없어요'**
  String get similarGroupEmptyTitle;

  /// No description provided for @similarGroupEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'질문이 삭제되었거나 묶음이 다시 계산되었어요.'**
  String get similarGroupEmptyBody;

  /// No description provided for @similarGroupNotFoundTitle.
  ///
  /// In ko, this message translates to:
  /// **'묶음을 찾을 수 없어요'**
  String get similarGroupNotFoundTitle;

  /// No description provided for @similarGroupNotFoundBody.
  ///
  /// In ko, this message translates to:
  /// **'다시 계산되어 바뀌었을 수 있어요.'**
  String get similarGroupNotFoundBody;

  /// No description provided for @similarGroupSummaryStats.
  ///
  /// In ko, this message translates to:
  /// **'{companies}개 회사, 질문 {questions}개'**
  String similarGroupSummaryStats(int companies, int questions);

  /// No description provided for @similarGroupSummaryRating.
  ///
  /// In ko, this message translates to:
  /// **'내 평가 평균 {average}점 {label}'**
  String similarGroupSummaryRating(String average, String label);

  /// No description provided for @groupMemberSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{company}, {position}, {round}차 면접, {date}. 질문: {content}. {type}, {category}. 자기 평가 {rating}점, {label}. 답변: {answer}.'**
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
  );

  /// No description provided for @manageCategories.
  ///
  /// In ko, this message translates to:
  /// **'관리'**
  String get manageCategories;

  /// No description provided for @manageCategoriesSemantics.
  ///
  /// In ko, this message translates to:
  /// **'직접 추가한 카테고리 관리'**
  String get manageCategoriesSemantics;

  /// No description provided for @manageSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'내 카테고리 관리'**
  String get manageSheetTitle;

  /// No description provided for @manageSheetSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'{type} · 직접 추가한 카테고리 {count}개'**
  String manageSheetSubtitle(String type, int count);

  /// No description provided for @builtInLockNote.
  ///
  /// In ko, this message translates to:
  /// **'기본 카테고리({names} 등 {count}개)는 이름을 바꾸거나 삭제할 수 없어요.'**
  String builtInLockNote(String names, int count);

  /// No description provided for @currentlySelectedCategory.
  ///
  /// In ko, this message translates to:
  /// **'지금 선택한 카테고리'**
  String get currentlySelectedCategory;

  /// No description provided for @renameCategory.
  ///
  /// In ko, this message translates to:
  /// **'이름 바꾸기'**
  String get renameCategory;

  /// No description provided for @renameCategorySemantics.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 이름 바꾸기'**
  String renameCategorySemantics(String name);

  /// No description provided for @deleteCategorySemantics.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 삭제'**
  String deleteCategorySemantics(String name);

  /// No description provided for @manageEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'직접 추가한 카테고리가 없어요'**
  String get manageEmptyTitle;

  /// No description provided for @manageEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'질문 폼의 ‘카테고리 추가’로 만든 카테고리만 여기서 이름을 바꾸거나 삭제할 수 있어요.'**
  String get manageEmptyBody;

  /// No description provided for @renameCategoryBody.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리의 새 이름을 입력하세요.'**
  String renameCategoryBody(String name);

  /// No description provided for @renameCategoryHelper.
  ///
  /// In ko, this message translates to:
  /// **'이 카테고리로 기록한 질문에도 새 이름이 보여요'**
  String get renameCategoryHelper;

  /// No description provided for @renameCategoryDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리가 이미 있어요. 다른 이름을 입력하세요.'**
  String renameCategoryDuplicate(String name);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리를 삭제할까요?'**
  String deleteCategoryTitle(String name);

  /// No description provided for @deleteCategoryBody.
  ///
  /// In ko, this message translates to:
  /// **'삭제하면 되돌릴 수 없어요. 이 카테고리로 기록한 질문이 있으면 삭제되지 않아요.'**
  String get deleteCategoryBody;

  /// No description provided for @categoryInUseTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 카테고리로 기록한 질문이 있어서 지금은 삭제할 수 없어요'**
  String get categoryInUseTitle;

  /// No description provided for @categoryInUseBody.
  ///
  /// In ko, this message translates to:
  /// **'기록은 그대로 안전해요. 질문들의 카테고리를 다른 것으로 바꾸면 삭제할 수 있어요.'**
  String get categoryInUseBody;

  /// No description provided for @viewCategoryQuestions.
  ///
  /// In ko, this message translates to:
  /// **'이 카테고리 질문 보기'**
  String get viewCategoryQuestions;

  /// No description provided for @categoryCannotChange.
  ///
  /// In ko, this message translates to:
  /// **'이 카테고리는 바꿀 수 없어요'**
  String get categoryCannotChange;

  /// No description provided for @categoryAlreadyDeleted.
  ///
  /// In ko, this message translates to:
  /// **'이미 삭제된 카테고리예요'**
  String get categoryAlreadyDeleted;

  /// No description provided for @categoryRenamedAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'이름을 ‘{name}’(으)로 바꿨어요'**
  String categoryRenamedAnnouncement(String name);

  /// No description provided for @categoryDeletedAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리를 삭제했어요'**
  String categoryDeletedAnnouncement(String name);

  /// No description provided for @categoryDeletedSelectionClearedAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'‘{name}’ 카테고리를 삭제했어요. 선택한 카테고리도 해제됐어요.'**
  String categoryDeletedSelectionClearedAnnouncement(String name);

  /// No description provided for @confirm.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get confirm;

  /// No description provided for @companyNameHint.
  ///
  /// In ko, this message translates to:
  /// **'지원한 회사 이름을 적어 주세요'**
  String get companyNameHint;

  /// No description provided for @companyNameTooLong.
  ///
  /// In ko, this message translates to:
  /// **'회사명은 100자 이하로 입력하세요'**
  String get companyNameTooLong;

  /// No description provided for @positionHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 백엔드 개발자'**
  String get positionHint;

  /// No description provided for @positionTooLong.
  ///
  /// In ko, this message translates to:
  /// **'포지션은 100자 이하로 입력하세요'**
  String get positionTooLong;

  /// No description provided for @sourceFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'지원 경로 *'**
  String get sourceFieldLabel;

  /// No description provided for @stageFormLabel.
  ///
  /// In ko, this message translates to:
  /// **'현재 단계 *'**
  String get stageFormLabel;

  /// No description provided for @stageResultInfo.
  ///
  /// In ko, this message translates to:
  /// **'결과는 ‘진행 중’으로 시작해요. 합격·불합격은 저장한 뒤 상세 화면에서 바꿀 수 있어요.'**
  String get stageResultInfo;

  /// No description provided for @stageNameTooLong.
  ///
  /// In ko, this message translates to:
  /// **'단계 이름은 100자 이하로 입력하세요'**
  String get stageNameTooLong;

  /// No description provided for @clearAppliedAt.
  ///
  /// In ko, this message translates to:
  /// **'지원일 지우기'**
  String get clearAppliedAt;

  /// No description provided for @clearDeadline.
  ///
  /// In ko, this message translates to:
  /// **'마감일 지우기'**
  String get clearDeadline;

  /// No description provided for @datePlaceholder.
  ///
  /// In ko, this message translates to:
  /// **'날짜 선택'**
  String get datePlaceholder;

  /// No description provided for @jobPostingUrlHint.
  ///
  /// In ko, this message translates to:
  /// **'https://'**
  String get jobPostingUrlHint;

  /// No description provided for @jobPostingUrlTooLong.
  ///
  /// In ko, this message translates to:
  /// **'공고 링크는 2000자 이하로 입력하세요'**
  String get jobPostingUrlTooLong;

  /// No description provided for @memoTooLong.
  ///
  /// In ko, this message translates to:
  /// **'메모는 1000자 이하로 입력하세요'**
  String get memoTooLong;

  /// No description provided for @editStageLockedNotice.
  ///
  /// In ko, this message translates to:
  /// **'결과가 ‘{result}’(으)로 확정되어 단계는 바꿀 수 없어요. 결과를 ‘진행 중’으로 되돌리면 지원 내역 화면에서 다시 바꿀 수 있어요.'**
  String editStageLockedNotice(String result);

  /// No description provided for @stageBoxSemantics.
  ///
  /// In ko, this message translates to:
  /// **'현재 단계, {stage}. {note}'**
  String stageBoxSemantics(String stage, String note);

  /// No description provided for @roundFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 차수 *'**
  String get roundFieldLabel;

  /// No description provided for @roundTooSmall.
  ///
  /// In ko, this message translates to:
  /// **'면접 차수는 1 이상이어야 합니다.'**
  String get roundTooSmall;

  /// No description provided for @roundValue.
  ///
  /// In ko, this message translates to:
  /// **'{round}차'**
  String roundValue(int round);

  /// No description provided for @decreaseRound.
  ///
  /// In ko, this message translates to:
  /// **'차수 줄이기'**
  String get decreaseRound;

  /// No description provided for @increaseRound.
  ///
  /// In ko, this message translates to:
  /// **'차수 늘리기'**
  String get increaseRound;

  /// No description provided for @roundSuggestionHelper.
  ///
  /// In ko, this message translates to:
  /// **'지난 면접({round}차 · {date}) 다음 차수로 채웠어요'**
  String roundSuggestionHelper(int round, String date);

  /// No description provided for @sameRoundNotice.
  ///
  /// In ko, this message translates to:
  /// **'이미 {round}차 면접 기록이 있어요 ({date}). 그대로 저장하면 {round}차 기록이 하나 더 생겨요.'**
  String sameRoundNotice(int round, String date);

  /// No description provided for @formatFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 형식 *'**
  String get formatFieldLabel;

  /// No description provided for @interviewedAtFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 일시 *'**
  String get interviewedAtFieldLabel;

  /// No description provided for @interviewDateSemanticsLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 날짜'**
  String get interviewDateSemanticsLabel;

  /// No description provided for @interviewTimeSemanticsLabel.
  ///
  /// In ko, this message translates to:
  /// **'면접 시간'**
  String get interviewTimeSemanticsLabel;

  /// No description provided for @timePlaceholder.
  ///
  /// In ko, this message translates to:
  /// **'선택'**
  String get timePlaceholder;

  /// No description provided for @reviewHint.
  ///
  /// In ko, this message translates to:
  /// **'분위기, 면접관, 아쉬웠던 점을 적어 두세요 (나중에 써도 돼요)'**
  String get reviewHint;

  /// No description provided for @reviewTooLong.
  ///
  /// In ko, this message translates to:
  /// **'면접 후기는 2000자 이하로 입력하세요.'**
  String get reviewTooLong;

  /// No description provided for @settingsInfoSection.
  ///
  /// In ko, this message translates to:
  /// **'정보'**
  String get settingsInfoSection;

  /// No description provided for @openSourceLicenses.
  ///
  /// In ko, this message translates to:
  /// **'오픈소스 라이선스'**
  String get openSourceLicenses;

  /// No description provided for @appVersion.
  ///
  /// In ko, this message translates to:
  /// **'앱 버전'**
  String get appVersion;

  /// No description provided for @appVersionValue.
  ///
  /// In ko, this message translates to:
  /// **'{version} ({build})'**
  String appVersionValue(String version, String build);

  /// No description provided for @appVersionSemantics.
  ///
  /// In ko, this message translates to:
  /// **'앱 버전 {version}, 빌드 {build}'**
  String appVersionSemantics(String version, String build);

  /// No description provided for @licensesServerModelsSection.
  ///
  /// In ko, this message translates to:
  /// **'서버에서 사용하는 모델'**
  String get licensesServerModelsSection;

  /// No description provided for @licensesServerModelsBody.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 질문 후보를 찾을 때 서버에서 사용해요. 앱에는 포함되어 있지 않아요.'**
  String get licensesServerModelsBody;

  /// No description provided for @licenseAuthorKey.
  ///
  /// In ko, this message translates to:
  /// **'만든 이'**
  String get licenseAuthorKey;

  /// No description provided for @licenseLicenseKey.
  ///
  /// In ko, this message translates to:
  /// **'라이선스'**
  String get licenseLicenseKey;

  /// No description provided for @licenseChangesKey.
  ///
  /// In ko, this message translates to:
  /// **'변경 사항'**
  String get licenseChangesKey;

  /// No description provided for @licenseRelationKey.
  ///
  /// In ko, this message translates to:
  /// **'관계'**
  String get licenseRelationKey;

  /// Only in the LicenseRegistry notice (the card links to the source instead)
  ///
  /// In ko, this message translates to:
  /// **'출처'**
  String get licenseSourceKey;

  /// No description provided for @koSrobertaChanges.
  ///
  /// In ko, this message translates to:
  /// **'제작자가 배포한 int8 ONNX 버전을 수정 없이 사용'**
  String get koSrobertaChanges;

  /// No description provided for @klueRobertaAuthor.
  ///
  /// In ko, this message translates to:
  /// **'KLUE Benchmark (Park 외, 2021)'**
  String get klueRobertaAuthor;

  /// No description provided for @klueRobertaRelation.
  ///
  /// In ko, this message translates to:
  /// **'ko-sroberta-multitask의 기반 모델'**
  String get klueRobertaRelation;

  /// Dataset card relation row; the handoff gives no copy for datasets
  ///
  /// In ko, this message translates to:
  /// **'서버 모델(ko-sroberta-multitask)을 학습시키는 데 사용한 데이터셋'**
  String get korNluDatasetsRelation;

  /// No description provided for @licensePaperKey.
  ///
  /// In ko, this message translates to:
  /// **'논문'**
  String get licensePaperKey;

  /// Only in the LicenseRegistry notice
  ///
  /// In ko, this message translates to:
  /// **'인용'**
  String get licenseCitationKey;

  /// No description provided for @viewDatasetPage.
  ///
  /// In ko, this message translates to:
  /// **'데이터셋 페이지 보기'**
  String get viewDatasetPage;

  /// No description provided for @viewDatasetPageSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{dataset} 데이터셋 페이지 보기'**
  String viewDatasetPageSemantics(String dataset);

  /// No description provided for @viewModelPage.
  ///
  /// In ko, this message translates to:
  /// **'모델 페이지 보기'**
  String get viewModelPage;

  /// No description provided for @viewModelPageSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{model} 모델 페이지 보기'**
  String viewModelPageSemantics(String model);

  /// No description provided for @ccBySaFullText.
  ///
  /// In ko, this message translates to:
  /// **'CC BY-SA 4.0 라이선스 전문'**
  String get ccBySaFullText;

  /// No description provided for @externalBrowserHint.
  ///
  /// In ko, this message translates to:
  /// **'외부 브라우저에서 열려요'**
  String get externalBrowserHint;

  /// No description provided for @bundledOpenSource.
  ///
  /// In ko, this message translates to:
  /// **'앱에 포함된 오픈소스'**
  String get bundledOpenSource;

  /// No description provided for @bundledOpenSourceBody.
  ///
  /// In ko, this message translates to:
  /// **'Flutter 패키지, Pretendard 글꼴, Material Icons'**
  String get bundledOpenSourceBody;

  /// Licenses page link failure (handoff 14); 05 keeps its own copy
  ///
  /// In ko, this message translates to:
  /// **'링크를 열지 못했어요'**
  String get linkOpenFailedShort;

  /// No description provided for @back.
  ///
  /// In ko, this message translates to:
  /// **'뒤로'**
  String get back;

  /// No description provided for @wordmark.
  ///
  /// In ko, this message translates to:
  /// **'interview-loop'**
  String get wordmark;

  /// No description provided for @login.
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get login;

  /// No description provided for @loginIntro.
  ///
  /// In ko, this message translates to:
  /// **'실제 면접에서 받은 질문을 기록하고, 여러 회사에서 반복된 질문을 다시 준비해요.'**
  String get loginIntro;

  /// No description provided for @emailLabel.
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get passwordLabel;

  /// No description provided for @passwordConfirmationLabel.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 확인'**
  String get passwordConfirmationLabel;

  /// No description provided for @showPassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 표시'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 숨기기'**
  String get hidePassword;

  /// No description provided for @showBothPasswords.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호와 비밀번호 확인 표시'**
  String get showBothPasswords;

  /// No description provided for @hideBothPasswords.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호와 비밀번호 확인 숨기기'**
  String get hideBothPasswords;

  /// No description provided for @loggingIn.
  ///
  /// In ko, this message translates to:
  /// **'로그인 중…'**
  String get loggingIn;

  /// No description provided for @loggingInAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'로그인 중'**
  String get loggingInAnnouncement;

  /// No description provided for @newHere.
  ///
  /// In ko, this message translates to:
  /// **'처음이신가요?'**
  String get newHere;

  /// No description provided for @signUp.
  ///
  /// In ko, this message translates to:
  /// **'회원가입'**
  String get signUp;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In ko, this message translates to:
  /// **'로그인이 만료되었어요'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredBody.
  ///
  /// In ko, this message translates to:
  /// **'다시 로그인하면 기록을 이어서 볼 수 있어요.'**
  String get sessionExpiredBody;

  /// No description provided for @storageErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'다시 로그인해 주세요'**
  String get storageErrorTitle;

  /// No description provided for @storageErrorBody.
  ///
  /// In ko, this message translates to:
  /// **'저장된 로그인 정보를 읽지 못했어요. 기록은 서버에 그대로 있어요.'**
  String get storageErrorBody;

  /// No description provided for @deleteNeedsLoginBody.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴하려면 다시 로그인한 뒤 설정에서 진행해 주세요.'**
  String get deleteNeedsLoginBody;

  /// No description provided for @deleteUnconfirmedBody.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴가 이미 완료되었을 수 있어요. 다시 로그인되지 않으면 탈퇴된 거예요.'**
  String get deleteUnconfirmedBody;

  /// No description provided for @wrongCredentialsTitle.
  ///
  /// In ko, this message translates to:
  /// **'이메일 또는 비밀번호가 맞지 않아요'**
  String get wrongCredentialsTitle;

  /// No description provided for @wrongCredentialsBody.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 재설정은 아직 지원하지 않아요. 눈 모양 버튼을 누르면 입력한 비밀번호를 확인할 수 있어요.'**
  String get wrongCredentialsBody;

  /// No description provided for @loginFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그인하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get loginFailed;

  /// No description provided for @loginFailedOffline.
  ///
  /// In ko, this message translates to:
  /// **'로그인하지 못했어요. 인터넷 연결을 확인해 주세요.'**
  String get loginFailedOffline;

  /// No description provided for @accountDeletedMessage.
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴가 완료되었어요. 그동안 이용해 주셔서 감사해요.'**
  String get accountDeletedMessage;

  /// No description provided for @emailRequired.
  ///
  /// In ko, this message translates to:
  /// **'이메일을 입력하세요.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In ko, this message translates to:
  /// **'올바른 이메일 주소를 입력하세요.'**
  String get emailInvalid;

  /// No description provided for @emailTooLong.
  ///
  /// In ko, this message translates to:
  /// **'이메일은 {max}자 이하로 입력하세요.'**
  String emailTooLong(int max);

  /// No description provided for @passwordRequired.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력하세요.'**
  String get passwordRequired;

  /// No description provided for @passwordLengthInvalid.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호는 8자 이상 64자 이하로 입력하세요.'**
  String get passwordLengthInvalid;

  /// No description provided for @passwordConfirmationRequired.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 한 번 더 입력하세요.'**
  String get passwordConfirmationRequired;

  /// No description provided for @passwordMismatch.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 서로 달라요.'**
  String get passwordMismatch;

  /// No description provided for @signUpEmailHelper.
  ///
  /// In ko, this message translates to:
  /// **'로그인할 때 쓰는 주소예요. 오타가 없는지 확인해 주세요.'**
  String get signUpEmailHelper;

  /// No description provided for @passwordLengthHelper.
  ///
  /// In ko, this message translates to:
  /// **'8자 이상 64자 이하'**
  String get passwordLengthHelper;

  /// No description provided for @noPasswordResetNote.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 재설정은 아직 지원하지 않아요. 잊으면 이 계정에 다시 로그인할 수 없으니 꼭 기억해 두세요.'**
  String get noPasswordResetNote;

  /// No description provided for @signUpPrivacyText.
  ///
  /// In ko, this message translates to:
  /// **'가입하기 전에 개인정보를 어떻게 다루는지 확인해 주세요.'**
  String get signUpPrivacyText;

  /// No description provided for @viewPrivacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침 보기'**
  String get viewPrivacyPolicy;

  /// No description provided for @signUpAction.
  ///
  /// In ko, this message translates to:
  /// **'가입하기'**
  String get signUpAction;

  /// No description provided for @signingUp.
  ///
  /// In ko, this message translates to:
  /// **'가입하는 중…'**
  String get signingUp;

  /// No description provided for @signingUpAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'가입하는 중'**
  String get signingUpAnnouncement;

  /// No description provided for @haveAccount.
  ///
  /// In ko, this message translates to:
  /// **'이미 계정이 있나요?'**
  String get haveAccount;

  /// No description provided for @emailTaken.
  ///
  /// In ko, this message translates to:
  /// **'이미 가입된 이메일이에요.'**
  String get emailTaken;

  /// No description provided for @loginWithThisEmail.
  ///
  /// In ko, this message translates to:
  /// **'이 이메일로 로그인'**
  String get loginWithThisEmail;

  /// No description provided for @signUpFailed.
  ///
  /// In ko, this message translates to:
  /// **'가입하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get signUpFailed;

  /// No description provided for @signUpFailedOffline.
  ///
  /// In ko, this message translates to:
  /// **'가입하지 못했어요. 인터넷 연결을 확인해 주세요.'**
  String get signUpFailedOffline;

  /// No description provided for @signUpDone.
  ///
  /// In ko, this message translates to:
  /// **'회원가입이 완료되었어요'**
  String get signUpDone;

  /// No description provided for @settingsAccountSection.
  ///
  /// In ko, this message translates to:
  /// **'계정'**
  String get settingsAccountSection;

  /// No description provided for @signedInAccount.
  ///
  /// In ko, this message translates to:
  /// **'로그인한 계정'**
  String get signedInAccount;

  /// No description provided for @accountSemantics.
  ///
  /// In ko, this message translates to:
  /// **'로그인한 계정, {email}'**
  String accountSemantics(String email);

  /// Semantics label of the skeleton; not in the handoff
  ///
  /// In ko, this message translates to:
  /// **'계정 정보를 불러오는 중'**
  String get loadingAccount;

  /// No description provided for @accountLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'계정 정보를 불러오지 못했어요'**
  String get accountLoadFailed;

  /// No description provided for @accountLoadFailedBody.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃과 탈퇴는 그대로 할 수 있어요'**
  String get accountLoadFailedBody;

  /// No description provided for @logout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get logout;

  /// No description provided for @logoutDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃할까요?'**
  String get logoutDialogTitle;

  /// No description provided for @logoutDialogBody.
  ///
  /// In ko, this message translates to:
  /// **'기록은 서버에 그대로 남아 있어요. 다시 로그인하면 이어서 볼 수 있어요.'**
  String get logoutDialogBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침'**
  String get privacyPolicy;

  /// No description provided for @deleteAccount.
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHeadline.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴하면 모든 기록이 삭제돼요'**
  String get deleteAccountHeadline;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ko, this message translates to:
  /// **'계정과 함께 아래 기록이 모두 지워져요.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountBodyWithEmail.
  ///
  /// In ko, this message translates to:
  /// **'{email} 계정과 함께 아래 기록이 모두 지워져요.'**
  String deleteAccountBodyWithEmail(String email);

  /// No description provided for @deletedApplications.
  ///
  /// In ko, this message translates to:
  /// **'지원 내역과 면접 기록'**
  String get deletedApplications;

  /// No description provided for @deletedQuestions.
  ///
  /// In ko, this message translates to:
  /// **'질문, 내 답변, 자기 평가'**
  String get deletedQuestions;

  /// No description provided for @deletedCategories.
  ///
  /// In ko, this message translates to:
  /// **'직접 추가한 카테고리'**
  String get deletedCategories;

  /// No description provided for @deletedLogin.
  ///
  /// In ko, this message translates to:
  /// **'로그인 정보'**
  String get deletedLogin;

  /// No description provided for @deleteAccountIrreversible.
  ///
  /// In ko, this message translates to:
  /// **'삭제한 기록은 되돌릴 수 없어요. 다시 가입해도 이전 기록은 돌아오지 않아요.'**
  String get deleteAccountIrreversible;

  /// No description provided for @deleteAccountAgree.
  ///
  /// In ko, this message translates to:
  /// **'위 내용을 확인했고, 모든 기록을 삭제하는 데 동의해요'**
  String get deleteAccountAgree;

  /// No description provided for @deletingAccount.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴 처리 중…'**
  String get deletingAccount;

  /// No description provided for @deletingAccountAnnouncement.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴 처리 중'**
  String get deletingAccountAnnouncement;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get deleteAccountFailed;

  /// No description provided for @weaknessSummaryTitle.
  ///
  /// In ko, this message translates to:
  /// **'다음 면접 전에 준비할 질문'**
  String get weaknessSummaryTitle;

  /// No description provided for @weaknessProgress.
  ///
  /// In ko, this message translates to:
  /// **'{total}개 중 {done}개 준비 완료'**
  String weaknessProgress(int total, int done);

  /// No description provided for @weaknessAllPrepared.
  ///
  /// In ko, this message translates to:
  /// **'{total}개 모두 준비 완료'**
  String weaknessAllPrepared(int total);

  /// No description provided for @weaknessRuleNote.
  ///
  /// In ko, this message translates to:
  /// **'자기 평가 1~2점인 질문이 자동으로 모여요.'**
  String get weaknessRuleNote;

  /// No description provided for @weaknessSummarySemantics.
  ///
  /// In ko, this message translates to:
  /// **'준비 현황: {progress}'**
  String weaknessSummarySemantics(String progress);

  /// Semantics label of 13's segments (aria-label in the mockup)
  ///
  /// In ko, this message translates to:
  /// **'준비 상태'**
  String get weaknessFilterLabel;

  /// No description provided for @weaknessFilterTodo.
  ///
  /// In ko, this message translates to:
  /// **'준비 전 {count}'**
  String weaknessFilterTodo(int count);

  /// No description provided for @weaknessFilterDone.
  ///
  /// In ko, this message translates to:
  /// **'준비 완료 {count}'**
  String weaknessFilterDone(int count);

  /// No description provided for @weaknessFilterAll.
  ///
  /// In ko, this message translates to:
  /// **'전체 {count}'**
  String weaknessFilterAll(int count);

  /// No description provided for @weaknessSortMostRepeated.
  ///
  /// In ko, this message translates to:
  /// **'반복 많은 순'**
  String get weaknessSortMostRepeated;

  /// No description provided for @weaknessSortLowestRating.
  ///
  /// In ko, this message translates to:
  /// **'평가 낮은 순'**
  String get weaknessSortLowestRating;

  /// No description provided for @weaknessSortMostRecent.
  ///
  /// In ko, this message translates to:
  /// **'최근 받은 순'**
  String get weaknessSortMostRecent;

  /// No description provided for @weaknessRecent.
  ///
  /// In ko, this message translates to:
  /// **'최근: {company} · {round}차 면접 · {date}'**
  String weaknessRecent(String company, int round, String date);

  /// No description provided for @weaknessSemanticsRating.
  ///
  /// In ko, this message translates to:
  /// **'자기 평가 {rating}점 {label}'**
  String weaknessSemanticsRating(int rating, String label);

  /// No description provided for @weaknessSemanticsRecent.
  ///
  /// In ko, this message translates to:
  /// **'최근 {company} {round}차 면접 {date}'**
  String weaknessSemanticsRecent(String company, int round, String date);

  /// No description provided for @weaknessSemanticsOpen.
  ///
  /// In ko, this message translates to:
  /// **'질문 기록 열기'**
  String get weaknessSemanticsOpen;

  /// No description provided for @markPrepared.
  ///
  /// In ko, this message translates to:
  /// **'준비 완료로 표시'**
  String get markPrepared;

  /// No description provided for @prepared.
  ///
  /// In ko, this message translates to:
  /// **'준비 완료'**
  String get prepared;

  /// No description provided for @preparedSemantics.
  ///
  /// In ko, this message translates to:
  /// **'준비 완료됨'**
  String get preparedSemantics;

  /// Semantics onTapHint of the 준비 완료 button; TalkBack reads it as '두 번 탭하여 …'
  ///
  /// In ko, this message translates to:
  /// **'준비 전으로 되돌리기'**
  String get unprepareTapHint;

  /// No description provided for @movedToPrepared.
  ///
  /// In ko, this message translates to:
  /// **'‘{question}’를 준비 완료로 옮겼어요'**
  String movedToPrepared(String question);

  /// No description provided for @movedToTodo.
  ///
  /// In ko, this message translates to:
  /// **'‘{question}’를 준비 전으로 옮겼어요'**
  String movedToTodo(String question);

  /// No description provided for @undo.
  ///
  /// In ko, this message translates to:
  /// **'실행 취소'**
  String get undo;

  /// No description provided for @weaknessEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'약점 노트가 비어 있어요'**
  String get weaknessEmptyTitle;

  /// No description provided for @weaknessEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'질문을 기록할 때 자기 평가를 1~2점으로 남기면 여기에 모여 다음 면접 준비 목록이 돼요.'**
  String get weaknessEmptyBody;

  /// No description provided for @weaknessAllDoneTitle.
  ///
  /// In ko, this message translates to:
  /// **'준비할 질문을 모두 끝냈어요'**
  String get weaknessAllDoneTitle;

  /// No description provided for @weaknessAllDoneBody.
  ///
  /// In ko, this message translates to:
  /// **'새 면접에서 1~2점을 받은 질문이 생기면 다시 여기에 추가돼요.'**
  String get weaknessAllDoneBody;

  /// No description provided for @showPrepared.
  ///
  /// In ko, this message translates to:
  /// **'준비 완료 목록 보기'**
  String get showPrepared;

  /// No description provided for @weaknessNoPreparedTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 준비 완료한 질문이 없어요'**
  String get weaknessNoPreparedTitle;

  /// No description provided for @weaknessErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'약점 노트를 불러오지 못했어요'**
  String get weaknessErrorTitle;

  /// No description provided for @weaknessLoadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'약점 노트를 불러오는 중'**
  String get weaknessLoadingSemantics;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
