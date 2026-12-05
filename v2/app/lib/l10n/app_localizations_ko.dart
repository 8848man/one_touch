// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => '폴더쏙';

  @override
  String get ok => '확인';

  @override
  String get cancel => '취소';

  @override
  String get close => '닫기';

  @override
  String get delete => '삭제';

  @override
  String get save => '저장';

  @override
  String get back => '뒤로';

  @override
  String get settings => '설정';

  @override
  String get retry => '다시 시도';

  @override
  String get permTitle => '시작하려면 권한이 필요해요';

  @override
  String get permCamera => '카메라';

  @override
  String get permCameraBody => '사진과 동영상을 찍어요.';

  @override
  String get permMedia => '사진 및 동영상';

  @override
  String get permMediaBody => '찍은 사진을 고른 앨범에 바로 저장하고, 기존 앨범을 불러와요.';

  @override
  String get permMic => '마이크 (선택)';

  @override
  String get permMicBody => '동영상 모드를 처음 켤 때 물어봐요. 허용하지 않으면 소리 없이 녹화돼요.';

  @override
  String get permDenied => '권한이 허용되지 않았어요. 다시 시도하거나 설정에서 직접 허용해 주세요.';

  @override
  String get permAllowStart => '허용하고 시작하기';

  @override
  String get openSettings => '설정 열기';

  @override
  String get paymentNotReady => '결제 기능은 아직 준비중입니다.';

  @override
  String get paymentTitle => '프리미엄으로 업그레이드';

  @override
  String freeLimitShort(int limit) {
    return '무료로는 앨범을 $limit개까지 켜 둘 수 있어요.';
  }

  @override
  String get benefitUnlimited => '켜 둘 수 있는 앨범 수 제한 없음';

  @override
  String get benefitAllChips => '모든 앨범을 카메라 칩에서 바로 선택';

  @override
  String get premium => '프리미엄';

  @override
  String get premiumPrice => '4,900원';

  @override
  String get payNow => '결제하기';

  @override
  String get restorePurchase => '구매 복원';

  @override
  String get plansTitle => '요금제 안내';

  @override
  String get planFree => '무료';

  @override
  String planFreeBody(int limit) {
    return '앨범을 $limit개까지 켜 두고 쓸 수 있어요.';
  }

  @override
  String get planPremiumBody =>
      '켜 둘 수 있는 앨범 수에 제한이 없어요.\n한 번 결제하면 계속 쓸 수 있어요 (정기 결제 없음).';

  @override
  String get startPremium => '프리미엄 시작하기';

  @override
  String get settingsPlanSection => '요금제';

  @override
  String get premiumTrialActive => '프리미엄 체험 중';

  @override
  String freePlanSummary(int limit) {
    return '무료 · 앨범 $limit개까지 켜기';
  }

  @override
  String get premiumTrial => '프리미엄 체험 (테스트)';

  @override
  String get premiumTrialBody => '결제 없이 앨범 수 제한을 풀어요';

  @override
  String get settingsDisplaySection => '화면';

  @override
  String get fontSize => '글꼴 크기';

  @override
  String get fontSizeSmall => '작게';

  @override
  String get fontSizeNormal => '보통';

  @override
  String get fontSizeLarge => '크게';

  @override
  String get fontSizeXLarge => '아주 크게';

  @override
  String get fontSizeNote => '휴대폰 글꼴 크기 설정에 곱해서 적용돼요.';

  @override
  String get fontSizePreview => '미리보기: 여행 앨범에 사진을 저장했어요.';

  @override
  String get language => '언어';

  @override
  String get languageSystem => '휴대폰 설정 따름';

  @override
  String get settingsAppSection => '앱';

  @override
  String get appInfo => '앱 정보';

  @override
  String get terms => '이용약관';

  @override
  String get contact => '문의하기';

  @override
  String get dataNotice => '데이터 안내';

  @override
  String get newAlbumTitle => '새로운 앨범 추가';

  @override
  String get albumNameHint => '앨범 이름';

  @override
  String get freeLimitTitle => '구매가 필요해요';

  @override
  String freeLimitBody(int limit) {
    return '무료로는 앨범을 $limit개까지 켜 둘 수 있어요. 다른 앨범을 끄거나 요금제를 확인해 주세요.';
  }

  @override
  String get viewPremium => '프리미엄 보기';

  @override
  String get deleteAlbumTitle => '앨범 삭제';

  @override
  String deleteAlbumConfirm(String name) {
    return '$name 앨범을 삭제하시겠습니까?';
  }

  @override
  String get albumHasNoPhotos => '이 앨범에는 사진이 없어요.';

  @override
  String deleteHow(String name) {
    return '$name 앨범을 어떻게 삭제할까요?';
  }

  @override
  String get removeFromAppOnly => '앱에서만 빼기';

  @override
  String get removeFromAppOnlyBody => '기기에 저장된 사진은 그대로 남아요.';

  @override
  String deleteWithPhotos(int count) {
    return '사진까지 삭제 ($count개)';
  }

  @override
  String get deleteWithPhotosBody => '사진·동영상이 휴지통으로 이동해요. 30일 뒤 완전히 삭제돼요.';

  @override
  String get deleteSureTitle => '정말 삭제할까요?';

  @override
  String deleteSystemCount(int count) {
    return '사진·동영상 $count개가 휴지통으로 이동해요.';
  }

  @override
  String deleteSystemNote(String name) {
    return '$name은(는) 기기 카메라나 다른 앱이 쓰는 폴더예요. 그 앱에서도 사진이 사라져요.';
  }

  @override
  String get deletePhotosTitle => '사진 삭제';

  @override
  String noTrashDelete(int count) {
    return '이 기기에는 휴지통이 없어 사진·동영상 $count개가 바로 삭제돼요.';
  }

  @override
  String get deleteFailed => '사진을 삭제하지 못했어요. 다시 시도해 주세요.';

  @override
  String get deleteCanceled => '삭제를 취소했어요.';

  @override
  String deletedAlbumAndPhotos(int count) {
    return '앨범과 사진 $count개를 삭제했어요.';
  }

  @override
  String deletedAlbumTrashed(int count) {
    return '앨범을 삭제하고 사진 $count개를 휴지통으로 옮겼어요.';
  }

  @override
  String get renameNameOnly => '이 기기에서는 앱 속 이름만 바뀌어요. 갤러리 폴더 이름은 그대로예요.';

  @override
  String get renameDenied => '갤러리 폴더 이름을 바꾸지 못했어요. 확인 창에서 허용해 주세요.';

  @override
  String get albumListTitle => '앨범 리스트';

  @override
  String get noAlbums => '아직 앨범이 없어요.';

  @override
  String get activeAlbums => '켜 둔 앨범';

  @override
  String get activeEmpty => '켜 둔 앨범이 없어요. 아래에서 스위치를 켜거나 끌어다 놓으세요.';

  @override
  String get inactiveAlbums => '꺼 둔 앨범';

  @override
  String get inactiveEmpty => '꺼 둔 앨범이 없어요.';

  @override
  String get editName => '이름 편집';

  @override
  String get actionFailed => '처리하지 못했어요. 다시 시도해 주세요.';

  @override
  String get noOtherAlbum => '옮길 다른 앨범이 없어요.';

  @override
  String movedTo(int count, String name) {
    return '$count개를 $name(으)로 옮겼어요.';
  }

  @override
  String get moveDenied => '옮기지 못했어요. 확인 창에서 허용해 주세요.';

  @override
  String get moveUnsupported => '이 기기(Android 10 이하)에서는 앨범 이동을 지원하지 않아요.';

  @override
  String deleteItemsConfirm(int count) {
    return '$count개 항목을 삭제할까요?';
  }

  @override
  String get noTrashNote => '이 기기에는 휴지통이 없어 바로 삭제돼요.';

  @override
  String deletedItems(int count) {
    return '$count개를 삭제했어요.';
  }

  @override
  String trashedItems(int count) {
    return '$count개를 휴지통으로 옮겼어요. 30일 안에 갤러리 앱에서 복원할 수 있어요.';
  }

  @override
  String get cancelSelection => '선택 취소';

  @override
  String selectedCount(int count) {
    return '$count개 선택';
  }

  @override
  String get selectAll => '전체 선택';

  @override
  String get deselectAll => '선택 해제';

  @override
  String get loadFailed => '사진을 불러오지 못했어요.';

  @override
  String get noPhotos => '아직 찍은 사진이 없어요.';

  @override
  String get moveToAlbum => '앨범 이동';

  @override
  String get moveTargetTitle => '어느 앨범으로 옮길까요?';

  @override
  String get playInGallery => '동영상은 갤러리 앱에서 재생해 주세요.';

  @override
  String get switchCamera => '전면/후면 전환';

  @override
  String get albumList => '앨범 리스트';

  @override
  String get createAlbumPrompt => '앨범을 만들어 주세요';

  @override
  String get turnOnAlbumPrompt => '표시할 앨범을 켜 주세요';

  @override
  String get viewAlbumPhotos => '앨범 사진 보기';

  @override
  String get newAlbum => '새 앨범';

  @override
  String get takePicture => '촬영';

  @override
  String get stopRecording => '녹화 정지';

  @override
  String get modePhoto => '사진';

  @override
  String get modeVideo => '동영상';

  @override
  String get saveFailed => '저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get noCamera => '사용할 수 있는 카메라가 없어요.';

  @override
  String get cameraOpenFailed => '카메라를 열 수 없어요.';

  @override
  String get micDenied => '마이크 권한이 없어 소리 없이 녹화돼요.';

  @override
  String get cameraNotReady => '카메라가 아직 준비되지 않았어요.';

  @override
  String get createAlbumFirst => '먼저 앨범을 만들어 주세요.';

  @override
  String get recordFailed => '녹화를 시작할 수 없어요.';

  @override
  String get nameEmpty => '앨범 이름을 입력해 주세요.';

  @override
  String get nameDuplicate => '동일한 이름의 앨범이 이미 존재합니다.';

  @override
  String nameTooLong(int max, int maxWide) {
    return '앨범 이름은 영문 $max자, 한글 $maxWide자까지 쓸 수 있어요.';
  }

  @override
  String get nameInvalidChars => '이름에 \\ / : * ? \" < > | 는 쓸 수 없어요.';

  @override
  String get resizeSections => '켜 둔 앨범 목록 크기 조절';

  @override
  String get contactBody => '불편한 점이나 바라는 기능이 있으면 알려주세요. 보통 영업일 기준 3일 안에 답장드려요.';

  @override
  String get contactEmail => '메일 주소';

  @override
  String get copyEmail => '메일 주소 복사';

  @override
  String get emailCopied => '메일 주소를 복사했어요.';

  @override
  String get termsKoreanOnly => '';

  @override
  String get docLoadFailed => '문서를 불러오지 못했어요.';

  @override
  String get premiumOriginalPrice => '9,800원';

  @override
  String get saleBadge => '50% 할인';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get flashOff => '플래시 끔';

  @override
  String get flashAuto => '플래시 자동';

  @override
  String get flashOn => '플래시 켬';

  @override
  String get timerOff => '타이머 끔';

  @override
  String timerSeconds(int seconds) {
    return '타이머 $seconds초';
  }

  @override
  String get cancelTimer => '타이머 취소';

  @override
  String get gridLines => '격자';

  @override
  String zoomTo(String zoom) {
    return '$zoom 줌';
  }

  @override
  String get premiumOwned => '프리미엄 사용 중';

  @override
  String get purchaseDone => '프리미엄이 적용됐어요. 고마워요!';

  @override
  String get purchasePending => '결제가 확인되면 프리미엄이 켜져요.';

  @override
  String get purchaseFailed => '결제하지 못했어요. 다시 시도해 주세요.';

  @override
  String get restoreDone => '구매 내역을 복원했어요.';

  @override
  String get restoreNone => '이 Google 계정에는 구매 내역이 없어요.';

  @override
  String get storeUnavailable => 'Play 스토어에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get purchaseNotice =>
      'Google Play로 1회 결제되며 정기 결제는 없어요. 구매 후 프리미엄 기능을 사용하면 청약철회가 제한될 수 있어요.';

  @override
  String get iosMoveUnsupported => '이 앨범에서는 사진을 옮길 수 없어요.';

  @override
  String get iosRenameDenied => '사진 앱의 앨범 이름을 바꾸지 못했어요. 사진 접근 권한을 확인해 주세요.';

  @override
  String get iosDeleteWithPhotosBody =>
      '사진 앱의 \'최근 삭제된 항목\'으로 이동해요. 다른 앨범에서도 사라져요.';

  @override
  String get iosStoreUnavailable => 'App Store에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get iosPurchaseNotice =>
      'App Store로 1회 결제되며 정기 결제는 없어요. 구매 후 프리미엄 기능을 사용하면 청약철회가 제한될 수 있어요.';

  @override
  String iosTrashedItems(int count) {
    return '$count개를 사진 앱의 \'최근 삭제된 항목\'으로 옮겼어요.';
  }

  @override
  String iosDeletedAlbumTrashed(int count) {
    return '앨범을 삭제하고 사진 $count개를 \'최근 삭제된 항목\'으로 옮겼어요.';
  }
}
