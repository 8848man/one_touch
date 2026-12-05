import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// App name. Same as android/app/src/main/res/values*/strings.xml app_name.
  ///
  /// In ko, this message translates to:
  /// **'폴더쏙'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get save;

  /// No description provided for @back.
  ///
  /// In ko, this message translates to:
  /// **'뒤로'**
  String get back;

  /// No description provided for @settings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settings;

  /// No description provided for @retry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get retry;

  /// No description provided for @permTitle.
  ///
  /// In ko, this message translates to:
  /// **'시작하려면 권한이 필요해요'**
  String get permTitle;

  /// No description provided for @permCamera.
  ///
  /// In ko, this message translates to:
  /// **'카메라'**
  String get permCamera;

  /// No description provided for @permCameraBody.
  ///
  /// In ko, this message translates to:
  /// **'사진과 동영상을 찍어요.'**
  String get permCameraBody;

  /// No description provided for @permMedia.
  ///
  /// In ko, this message translates to:
  /// **'사진 및 동영상'**
  String get permMedia;

  /// No description provided for @permMediaBody.
  ///
  /// In ko, this message translates to:
  /// **'찍은 사진을 고른 앨범에 바로 저장하고, 기존 앨범을 불러와요.'**
  String get permMediaBody;

  /// No description provided for @permMic.
  ///
  /// In ko, this message translates to:
  /// **'마이크 (선택)'**
  String get permMic;

  /// No description provided for @permMicBody.
  ///
  /// In ko, this message translates to:
  /// **'동영상 모드를 처음 켤 때 물어봐요. 허용하지 않으면 소리 없이 녹화돼요.'**
  String get permMicBody;

  /// No description provided for @permDenied.
  ///
  /// In ko, this message translates to:
  /// **'권한이 허용되지 않았어요. 다시 시도하거나 설정에서 직접 허용해 주세요.'**
  String get permDenied;

  /// No description provided for @permAllowStart.
  ///
  /// In ko, this message translates to:
  /// **'허용하고 시작하기'**
  String get permAllowStart;

  /// No description provided for @openSettings.
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get openSettings;

  /// No description provided for @paymentNotReady.
  ///
  /// In ko, this message translates to:
  /// **'결제 기능은 아직 준비중입니다.'**
  String get paymentNotReady;

  /// No description provided for @paymentTitle.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄으로 업그레이드'**
  String get paymentTitle;

  /// No description provided for @freeLimitShort.
  ///
  /// In ko, this message translates to:
  /// **'무료로는 앨범을 {limit}개까지 켜 둘 수 있어요.'**
  String freeLimitShort(int limit);

  /// No description provided for @benefitUnlimited.
  ///
  /// In ko, this message translates to:
  /// **'켜 둘 수 있는 앨범 수 제한 없음'**
  String get benefitUnlimited;

  /// No description provided for @benefitAllChips.
  ///
  /// In ko, this message translates to:
  /// **'모든 앨범을 카메라 칩에서 바로 선택'**
  String get benefitAllChips;

  /// No description provided for @premium.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄'**
  String get premium;

  /// No description provided for @premiumPrice.
  ///
  /// In ko, this message translates to:
  /// **'4,900원'**
  String get premiumPrice;

  /// No description provided for @payNow.
  ///
  /// In ko, this message translates to:
  /// **'결제하기'**
  String get payNow;

  /// No description provided for @restorePurchase.
  ///
  /// In ko, this message translates to:
  /// **'구매 복원'**
  String get restorePurchase;

  /// No description provided for @plansTitle.
  ///
  /// In ko, this message translates to:
  /// **'요금제 안내'**
  String get plansTitle;

  /// No description provided for @planFree.
  ///
  /// In ko, this message translates to:
  /// **'무료'**
  String get planFree;

  /// No description provided for @planFreeBody.
  ///
  /// In ko, this message translates to:
  /// **'앨범을 {limit}개까지 켜 두고 쓸 수 있어요.'**
  String planFreeBody(int limit);

  /// No description provided for @planPremiumBody.
  ///
  /// In ko, this message translates to:
  /// **'켜 둘 수 있는 앨범 수에 제한이 없어요.\n한 번 결제하면 계속 쓸 수 있어요 (정기 결제 없음).'**
  String get planPremiumBody;

  /// No description provided for @startPremium.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 시작하기'**
  String get startPremium;

  /// No description provided for @settingsPlanSection.
  ///
  /// In ko, this message translates to:
  /// **'요금제'**
  String get settingsPlanSection;

  /// No description provided for @premiumTrialActive.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 체험 중'**
  String get premiumTrialActive;

  /// No description provided for @freePlanSummary.
  ///
  /// In ko, this message translates to:
  /// **'무료 · 앨범 {limit}개까지 켜기'**
  String freePlanSummary(int limit);

  /// No description provided for @premiumTrial.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 체험 (테스트)'**
  String get premiumTrial;

  /// No description provided for @premiumTrialBody.
  ///
  /// In ko, this message translates to:
  /// **'결제 없이 앨범 수 제한을 풀어요'**
  String get premiumTrialBody;

  /// No description provided for @settingsDisplaySection.
  ///
  /// In ko, this message translates to:
  /// **'화면'**
  String get settingsDisplaySection;

  /// No description provided for @fontSize.
  ///
  /// In ko, this message translates to:
  /// **'글꼴 크기'**
  String get fontSize;

  /// No description provided for @fontSizeSmall.
  ///
  /// In ko, this message translates to:
  /// **'작게'**
  String get fontSizeSmall;

  /// No description provided for @fontSizeNormal.
  ///
  /// In ko, this message translates to:
  /// **'보통'**
  String get fontSizeNormal;

  /// No description provided for @fontSizeLarge.
  ///
  /// In ko, this message translates to:
  /// **'크게'**
  String get fontSizeLarge;

  /// No description provided for @fontSizeXLarge.
  ///
  /// In ko, this message translates to:
  /// **'아주 크게'**
  String get fontSizeXLarge;

  /// No description provided for @fontSizeNote.
  ///
  /// In ko, this message translates to:
  /// **'휴대폰 글꼴 크기 설정에 곱해서 적용돼요.'**
  String get fontSizeNote;

  /// No description provided for @fontSizePreview.
  ///
  /// In ko, this message translates to:
  /// **'미리보기: 여행 앨범에 사진을 저장했어요.'**
  String get fontSizePreview;

  /// No description provided for @language.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In ko, this message translates to:
  /// **'휴대폰 설정 따름'**
  String get languageSystem;

  /// No description provided for @settingsAppSection.
  ///
  /// In ko, this message translates to:
  /// **'앱'**
  String get settingsAppSection;

  /// No description provided for @appInfo.
  ///
  /// In ko, this message translates to:
  /// **'앱 정보'**
  String get appInfo;

  /// No description provided for @terms.
  ///
  /// In ko, this message translates to:
  /// **'이용약관'**
  String get terms;

  /// No description provided for @contact.
  ///
  /// In ko, this message translates to:
  /// **'문의하기'**
  String get contact;

  /// No description provided for @dataNotice.
  ///
  /// In ko, this message translates to:
  /// **'데이터 안내'**
  String get dataNotice;

  /// No description provided for @newAlbumTitle.
  ///
  /// In ko, this message translates to:
  /// **'새로운 앨범 추가'**
  String get newAlbumTitle;

  /// No description provided for @albumNameHint.
  ///
  /// In ko, this message translates to:
  /// **'앨범 이름'**
  String get albumNameHint;

  /// No description provided for @freeLimitTitle.
  ///
  /// In ko, this message translates to:
  /// **'구매가 필요해요'**
  String get freeLimitTitle;

  /// No description provided for @freeLimitBody.
  ///
  /// In ko, this message translates to:
  /// **'무료로는 앨범을 {limit}개까지 켜 둘 수 있어요. 다른 앨범을 끄거나 요금제를 확인해 주세요.'**
  String freeLimitBody(int limit);

  /// No description provided for @viewPremium.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 보기'**
  String get viewPremium;

  /// No description provided for @deleteAlbumTitle.
  ///
  /// In ko, this message translates to:
  /// **'앨범 삭제'**
  String get deleteAlbumTitle;

  /// No description provided for @deleteAlbumConfirm.
  ///
  /// In ko, this message translates to:
  /// **'{name} 앨범을 삭제하시겠습니까?'**
  String deleteAlbumConfirm(String name);

  /// No description provided for @albumHasNoPhotos.
  ///
  /// In ko, this message translates to:
  /// **'이 앨범에는 사진이 없어요.'**
  String get albumHasNoPhotos;

  /// No description provided for @deleteHow.
  ///
  /// In ko, this message translates to:
  /// **'{name} 앨범을 어떻게 삭제할까요?'**
  String deleteHow(String name);

  /// No description provided for @removeFromAppOnly.
  ///
  /// In ko, this message translates to:
  /// **'앱에서만 빼기'**
  String get removeFromAppOnly;

  /// No description provided for @removeFromAppOnlyBody.
  ///
  /// In ko, this message translates to:
  /// **'기기에 저장된 사진은 그대로 남아요.'**
  String get removeFromAppOnlyBody;

  /// No description provided for @deleteWithPhotos.
  ///
  /// In ko, this message translates to:
  /// **'사진까지 삭제 ({count}개)'**
  String deleteWithPhotos(int count);

  /// No description provided for @deleteWithPhotosBody.
  ///
  /// In ko, this message translates to:
  /// **'사진·동영상이 휴지통으로 이동해요. 30일 뒤 완전히 삭제돼요.'**
  String get deleteWithPhotosBody;

  /// No description provided for @deleteSureTitle.
  ///
  /// In ko, this message translates to:
  /// **'정말 삭제할까요?'**
  String get deleteSureTitle;

  /// No description provided for @deleteSystemCount.
  ///
  /// In ko, this message translates to:
  /// **'사진·동영상 {count}개가 휴지통으로 이동해요.'**
  String deleteSystemCount(int count);

  /// No description provided for @deleteSystemNote.
  ///
  /// In ko, this message translates to:
  /// **'{name}은(는) 기기 카메라나 다른 앱이 쓰는 폴더예요. 그 앱에서도 사진이 사라져요.'**
  String deleteSystemNote(String name);

  /// No description provided for @deletePhotosTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 삭제'**
  String get deletePhotosTitle;

  /// No description provided for @noTrashDelete.
  ///
  /// In ko, this message translates to:
  /// **'이 기기에는 휴지통이 없어 사진·동영상 {count}개가 바로 삭제돼요.'**
  String noTrashDelete(int count);

  /// No description provided for @deleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 삭제하지 못했어요. 다시 시도해 주세요.'**
  String get deleteFailed;

  /// No description provided for @deleteCanceled.
  ///
  /// In ko, this message translates to:
  /// **'삭제를 취소했어요.'**
  String get deleteCanceled;

  /// No description provided for @deletedAlbumAndPhotos.
  ///
  /// In ko, this message translates to:
  /// **'앨범과 사진 {count}개를 삭제했어요.'**
  String deletedAlbumAndPhotos(int count);

  /// No description provided for @deletedAlbumTrashed.
  ///
  /// In ko, this message translates to:
  /// **'앨범을 삭제하고 사진 {count}개를 휴지통으로 옮겼어요.'**
  String deletedAlbumTrashed(int count);

  /// No description provided for @renameNameOnly.
  ///
  /// In ko, this message translates to:
  /// **'이 기기에서는 앱 속 이름만 바뀌어요. 갤러리 폴더 이름은 그대로예요.'**
  String get renameNameOnly;

  /// No description provided for @renameDenied.
  ///
  /// In ko, this message translates to:
  /// **'갤러리 폴더 이름을 바꾸지 못했어요. 확인 창에서 허용해 주세요.'**
  String get renameDenied;

  /// No description provided for @albumListTitle.
  ///
  /// In ko, this message translates to:
  /// **'앨범 리스트'**
  String get albumListTitle;

  /// No description provided for @noAlbums.
  ///
  /// In ko, this message translates to:
  /// **'아직 앨범이 없어요.'**
  String get noAlbums;

  /// No description provided for @activeAlbums.
  ///
  /// In ko, this message translates to:
  /// **'켜 둔 앨범'**
  String get activeAlbums;

  /// No description provided for @activeEmpty.
  ///
  /// In ko, this message translates to:
  /// **'켜 둔 앨범이 없어요. 아래에서 스위치를 켜거나 끌어다 놓으세요.'**
  String get activeEmpty;

  /// No description provided for @inactiveAlbums.
  ///
  /// In ko, this message translates to:
  /// **'꺼 둔 앨범'**
  String get inactiveAlbums;

  /// No description provided for @inactiveEmpty.
  ///
  /// In ko, this message translates to:
  /// **'꺼 둔 앨범이 없어요.'**
  String get inactiveEmpty;

  /// No description provided for @editName.
  ///
  /// In ko, this message translates to:
  /// **'이름 편집'**
  String get editName;

  /// No description provided for @actionFailed.
  ///
  /// In ko, this message translates to:
  /// **'처리하지 못했어요. 다시 시도해 주세요.'**
  String get actionFailed;

  /// No description provided for @noOtherAlbum.
  ///
  /// In ko, this message translates to:
  /// **'옮길 다른 앨범이 없어요.'**
  String get noOtherAlbum;

  /// No description provided for @movedTo.
  ///
  /// In ko, this message translates to:
  /// **'{count}개를 {name}(으)로 옮겼어요.'**
  String movedTo(int count, String name);

  /// No description provided for @moveDenied.
  ///
  /// In ko, this message translates to:
  /// **'옮기지 못했어요. 확인 창에서 허용해 주세요.'**
  String get moveDenied;

  /// No description provided for @moveUnsupported.
  ///
  /// In ko, this message translates to:
  /// **'이 기기(Android 10 이하)에서는 앨범 이동을 지원하지 않아요.'**
  String get moveUnsupported;

  /// No description provided for @deleteItemsConfirm.
  ///
  /// In ko, this message translates to:
  /// **'{count}개 항목을 삭제할까요?'**
  String deleteItemsConfirm(int count);

  /// No description provided for @noTrashNote.
  ///
  /// In ko, this message translates to:
  /// **'이 기기에는 휴지통이 없어 바로 삭제돼요.'**
  String get noTrashNote;

  /// No description provided for @deletedItems.
  ///
  /// In ko, this message translates to:
  /// **'{count}개를 삭제했어요.'**
  String deletedItems(int count);

  /// No description provided for @trashedItems.
  ///
  /// In ko, this message translates to:
  /// **'{count}개를 휴지통으로 옮겼어요. 30일 안에 갤러리 앱에서 복원할 수 있어요.'**
  String trashedItems(int count);

  /// No description provided for @cancelSelection.
  ///
  /// In ko, this message translates to:
  /// **'선택 취소'**
  String get cancelSelection;

  /// No description provided for @selectedCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개 선택'**
  String selectedCount(int count);

  /// No description provided for @selectAll.
  ///
  /// In ko, this message translates to:
  /// **'전체 선택'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In ko, this message translates to:
  /// **'선택 해제'**
  String get deselectAll;

  /// No description provided for @loadFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러오지 못했어요.'**
  String get loadFailed;

  /// No description provided for @noPhotos.
  ///
  /// In ko, this message translates to:
  /// **'아직 찍은 사진이 없어요.'**
  String get noPhotos;

  /// No description provided for @moveToAlbum.
  ///
  /// In ko, this message translates to:
  /// **'앨범 이동'**
  String get moveToAlbum;

  /// No description provided for @moveTargetTitle.
  ///
  /// In ko, this message translates to:
  /// **'어느 앨범으로 옮길까요?'**
  String get moveTargetTitle;

  /// No description provided for @playInGallery.
  ///
  /// In ko, this message translates to:
  /// **'동영상은 갤러리 앱에서 재생해 주세요.'**
  String get playInGallery;

  /// No description provided for @switchCamera.
  ///
  /// In ko, this message translates to:
  /// **'전면/후면 전환'**
  String get switchCamera;

  /// No description provided for @albumList.
  ///
  /// In ko, this message translates to:
  /// **'앨범 리스트'**
  String get albumList;

  /// No description provided for @createAlbumPrompt.
  ///
  /// In ko, this message translates to:
  /// **'앨범을 만들어 주세요'**
  String get createAlbumPrompt;

  /// No description provided for @turnOnAlbumPrompt.
  ///
  /// In ko, this message translates to:
  /// **'표시할 앨범을 켜 주세요'**
  String get turnOnAlbumPrompt;

  /// No description provided for @viewAlbumPhotos.
  ///
  /// In ko, this message translates to:
  /// **'앨범 사진 보기'**
  String get viewAlbumPhotos;

  /// No description provided for @newAlbum.
  ///
  /// In ko, this message translates to:
  /// **'새 앨범'**
  String get newAlbum;

  /// No description provided for @takePicture.
  ///
  /// In ko, this message translates to:
  /// **'촬영'**
  String get takePicture;

  /// No description provided for @stopRecording.
  ///
  /// In ko, this message translates to:
  /// **'녹화 정지'**
  String get stopRecording;

  /// No description provided for @modePhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get modePhoto;

  /// No description provided for @modeVideo.
  ///
  /// In ko, this message translates to:
  /// **'동영상'**
  String get modeVideo;

  /// No description provided for @saveFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 시도해 주세요.'**
  String get saveFailed;

  /// No description provided for @noCamera.
  ///
  /// In ko, this message translates to:
  /// **'사용할 수 있는 카메라가 없어요.'**
  String get noCamera;

  /// No description provided for @cameraOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'카메라를 열 수 없어요.'**
  String get cameraOpenFailed;

  /// No description provided for @micDenied.
  ///
  /// In ko, this message translates to:
  /// **'마이크 권한이 없어 소리 없이 녹화돼요.'**
  String get micDenied;

  /// No description provided for @cameraNotReady.
  ///
  /// In ko, this message translates to:
  /// **'카메라가 아직 준비되지 않았어요.'**
  String get cameraNotReady;

  /// No description provided for @createAlbumFirst.
  ///
  /// In ko, this message translates to:
  /// **'먼저 앨범을 만들어 주세요.'**
  String get createAlbumFirst;

  /// No description provided for @recordFailed.
  ///
  /// In ko, this message translates to:
  /// **'녹화를 시작할 수 없어요.'**
  String get recordFailed;

  /// No description provided for @nameEmpty.
  ///
  /// In ko, this message translates to:
  /// **'앨범 이름을 입력해 주세요.'**
  String get nameEmpty;

  /// No description provided for @nameDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'동일한 이름의 앨범이 이미 존재합니다.'**
  String get nameDuplicate;

  /// No description provided for @nameTooLong.
  ///
  /// In ko, this message translates to:
  /// **'앨범 이름은 영문 {max}자, 한글 {maxWide}자까지 쓸 수 있어요.'**
  String nameTooLong(int max, int maxWide);

  /// No description provided for @nameInvalidChars.
  ///
  /// In ko, this message translates to:
  /// **'이름에 \\ / : * ? \" < > | 는 쓸 수 없어요.'**
  String get nameInvalidChars;

  /// No description provided for @resizeSections.
  ///
  /// In ko, this message translates to:
  /// **'켜 둔 앨범 목록 크기 조절'**
  String get resizeSections;

  /// No description provided for @contactBody.
  ///
  /// In ko, this message translates to:
  /// **'불편한 점이나 바라는 기능이 있으면 알려주세요. 보통 영업일 기준 3일 안에 답장드려요.'**
  String get contactBody;

  /// No description provided for @contactEmail.
  ///
  /// In ko, this message translates to:
  /// **'메일 주소'**
  String get contactEmail;

  /// No description provided for @copyEmail.
  ///
  /// In ko, this message translates to:
  /// **'메일 주소 복사'**
  String get copyEmail;

  /// No description provided for @emailCopied.
  ///
  /// In ko, this message translates to:
  /// **'메일 주소를 복사했어요.'**
  String get emailCopied;

  /// No description provided for @termsKoreanOnly.
  ///
  /// In ko, this message translates to:
  /// **''**
  String get termsKoreanOnly;

  /// No description provided for @docLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'문서를 불러오지 못했어요.'**
  String get docLoadFailed;

  /// Regular price, shown struck through next to premiumPrice.
  ///
  /// In ko, this message translates to:
  /// **'9,800원'**
  String get premiumOriginalPrice;

  /// No description provided for @saleBadge.
  ///
  /// In ko, this message translates to:
  /// **'50% 할인'**
  String get saleBadge;

  /// No description provided for @privacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침'**
  String get privacyPolicy;

  /// No description provided for @flashOff.
  ///
  /// In ko, this message translates to:
  /// **'플래시 끔'**
  String get flashOff;

  /// No description provided for @flashAuto.
  ///
  /// In ko, this message translates to:
  /// **'플래시 자동'**
  String get flashAuto;

  /// No description provided for @flashOn.
  ///
  /// In ko, this message translates to:
  /// **'플래시 켬'**
  String get flashOn;

  /// No description provided for @timerOff.
  ///
  /// In ko, this message translates to:
  /// **'타이머 끔'**
  String get timerOff;

  /// No description provided for @timerSeconds.
  ///
  /// In ko, this message translates to:
  /// **'타이머 {seconds}초'**
  String timerSeconds(int seconds);

  /// No description provided for @cancelTimer.
  ///
  /// In ko, this message translates to:
  /// **'타이머 취소'**
  String get cancelTimer;

  /// No description provided for @gridLines.
  ///
  /// In ko, this message translates to:
  /// **'격자'**
  String get gridLines;

  /// No description provided for @zoomTo.
  ///
  /// In ko, this message translates to:
  /// **'{zoom} 줌'**
  String zoomTo(String zoom);

  /// No description provided for @premiumOwned.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 사용 중'**
  String get premiumOwned;

  /// No description provided for @purchaseDone.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄이 적용됐어요. 고마워요!'**
  String get purchaseDone;

  /// No description provided for @purchasePending.
  ///
  /// In ko, this message translates to:
  /// **'결제가 확인되면 프리미엄이 켜져요.'**
  String get purchasePending;

  /// No description provided for @purchaseFailed.
  ///
  /// In ko, this message translates to:
  /// **'결제하지 못했어요. 다시 시도해 주세요.'**
  String get purchaseFailed;

  /// No description provided for @restoreDone.
  ///
  /// In ko, this message translates to:
  /// **'구매 내역을 복원했어요.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In ko, this message translates to:
  /// **'이 Google 계정에는 구매 내역이 없어요.'**
  String get restoreNone;

  /// No description provided for @storeUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'Play 스토어에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.'**
  String get storeUnavailable;

  /// No description provided for @purchaseNotice.
  ///
  /// In ko, this message translates to:
  /// **'Google Play로 1회 결제되며 정기 결제는 없어요. 구매 후 프리미엄 기능을 사용하면 청약철회가 제한될 수 있어요.'**
  String get purchaseNotice;

  /// No description provided for @iosMoveUnsupported.
  ///
  /// In ko, this message translates to:
  /// **'이 앨범에서는 사진을 옮길 수 없어요.'**
  String get iosMoveUnsupported;

  /// No description provided for @iosRenameDenied.
  ///
  /// In ko, this message translates to:
  /// **'사진 앱의 앨범 이름을 바꾸지 못했어요. 사진 접근 권한을 확인해 주세요.'**
  String get iosRenameDenied;

  /// No description provided for @iosDeleteWithPhotosBody.
  ///
  /// In ko, this message translates to:
  /// **'사진 앱의 \'최근 삭제된 항목\'으로 이동해요. 다른 앨범에서도 사라져요.'**
  String get iosDeleteWithPhotosBody;

  /// No description provided for @iosStoreUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'App Store에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.'**
  String get iosStoreUnavailable;

  /// No description provided for @iosPurchaseNotice.
  ///
  /// In ko, this message translates to:
  /// **'App Store로 1회 결제되며 정기 결제는 없어요. 구매 후 프리미엄 기능을 사용하면 청약철회가 제한될 수 있어요.'**
  String get iosPurchaseNotice;

  /// No description provided for @iosTrashedItems.
  ///
  /// In ko, this message translates to:
  /// **'{count}개를 사진 앱의 \'최근 삭제된 항목\'으로 옮겼어요.'**
  String iosTrashedItems(int count);

  /// No description provided for @iosDeletedAlbumTrashed.
  ///
  /// In ko, this message translates to:
  /// **'앨범을 삭제하고 사진 {count}개를 \'최근 삭제된 항목\'으로 옮겼어요.'**
  String iosDeletedAlbumTrashed(int count);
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
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
