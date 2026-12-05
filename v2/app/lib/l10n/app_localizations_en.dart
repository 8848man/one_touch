// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => '폴더쏙';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get back => 'Back';

  @override
  String get settings => 'Settings';

  @override
  String get retry => 'Try again';

  @override
  String get permTitle => 'A few permissions to get started';

  @override
  String get permCamera => 'Camera';

  @override
  String get permCameraBody => 'To take photos and videos.';

  @override
  String get permMedia => 'Photos and videos';

  @override
  String get permMediaBody =>
      'To save shots straight into the album you picked and to load your existing albums.';

  @override
  String get permMic => 'Microphone (optional)';

  @override
  String get permMicBody =>
      'Asked the first time you switch to video. Without it, videos are recorded without sound.';

  @override
  String get permDenied =>
      'Permission was not granted. Try again, or allow it in Settings.';

  @override
  String get permAllowStart => 'Allow and start';

  @override
  String get openSettings => 'Open settings';

  @override
  String get paymentNotReady => 'Payments are not available yet.';

  @override
  String get paymentTitle => 'Upgrade to Premium';

  @override
  String freeLimitShort(int limit) {
    return 'The free plan keeps up to $limit albums switched on.';
  }

  @override
  String get benefitUnlimited => 'No limit on albums switched on';

  @override
  String get benefitAllChips => 'Pick any album right from the camera';

  @override
  String get premium => 'Premium';

  @override
  String get premiumPrice => '₩4,900';

  @override
  String get payNow => 'Purchase';

  @override
  String get restorePurchase => 'Restore purchase';

  @override
  String get plansTitle => 'Plans';

  @override
  String get planFree => 'Free';

  @override
  String planFreeBody(int limit) {
    return 'Keep up to $limit albums switched on.';
  }

  @override
  String get planPremiumBody =>
      'No limit on albums switched on.\nPay once, keep it — no subscription.';

  @override
  String get startPremium => 'Get Premium';

  @override
  String get settingsPlanSection => 'Plan';

  @override
  String get premiumTrialActive => 'Premium trial on';

  @override
  String freePlanSummary(int limit) {
    return 'Free · up to $limit albums on';
  }

  @override
  String get premiumTrial => 'Premium trial (testing)';

  @override
  String get premiumTrialBody => 'Removes the album limit without paying';

  @override
  String get settingsDisplaySection => 'Display';

  @override
  String get fontSize => 'Text size';

  @override
  String get fontSizeSmall => 'Small';

  @override
  String get fontSizeNormal => 'Default';

  @override
  String get fontSizeLarge => 'Large';

  @override
  String get fontSizeXLarge => 'Extra large';

  @override
  String get fontSizeNote =>
      'Applied on top of your phone\'s text size setting.';

  @override
  String get fontSizePreview => 'Preview: Photo saved to your Trip album.';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Use phone setting';

  @override
  String get settingsAppSection => 'App';

  @override
  String get appInfo => 'About';

  @override
  String get terms => 'Terms of use';

  @override
  String get contact => 'Contact us';

  @override
  String get dataNotice => 'Your data';

  @override
  String get newAlbumTitle => 'New album';

  @override
  String get albumNameHint => 'Album name';

  @override
  String get freeLimitTitle => 'Upgrade needed';

  @override
  String freeLimitBody(int limit) {
    return 'The free plan keeps up to $limit albums switched on. Switch another album off, or see the plans.';
  }

  @override
  String get viewPremium => 'See Premium';

  @override
  String get deleteAlbumTitle => 'Delete album';

  @override
  String deleteAlbumConfirm(String name) {
    return 'Delete the album \"$name\"?';
  }

  @override
  String get albumHasNoPhotos => 'This album has no photos.';

  @override
  String deleteHow(String name) {
    return 'How do you want to delete \"$name\"?';
  }

  @override
  String get removeFromAppOnly => 'Remove from the app only';

  @override
  String get removeFromAppOnlyBody =>
      'Photos on your phone stay where they are.';

  @override
  String deleteWithPhotos(int count) {
    return 'Delete with photos ($count)';
  }

  @override
  String get deleteWithPhotosBody =>
      'Photos and videos move to the trash and are deleted for good after 30 days.';

  @override
  String get deleteSureTitle => 'Delete for real?';

  @override
  String deleteSystemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos and videos move',
      one: '1 photo or video moves',
    );
    return '$_temp0 to the trash.';
  }

  @override
  String deleteSystemNote(String name) {
    return '\"$name\" is a folder your camera or another app uses. The photos will disappear there too.';
  }

  @override
  String get deletePhotosTitle => 'Delete photos';

  @override
  String noTrashDelete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos and videos are',
      one: '1 photo or video is',
    );
    return 'This phone has no trash, so $_temp0 deleted right away.';
  }

  @override
  String get deleteFailed => 'Couldn\'t delete the photos. Please try again.';

  @override
  String get deleteCanceled => 'Deletion canceled.';

  @override
  String deletedAlbumAndPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return 'Deleted the album and $_temp0.';
  }

  @override
  String deletedAlbumTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return 'Deleted the album and moved $_temp0 to the trash.';
  }

  @override
  String get renameNameOnly =>
      'On this phone only the name in the app changes; the gallery folder keeps its name.';

  @override
  String get renameDenied =>
      'Couldn\'t rename the gallery folder. Please allow it in the confirmation.';

  @override
  String get albumListTitle => 'Albums';

  @override
  String get noAlbums => 'No albums yet.';

  @override
  String get activeAlbums => 'On';

  @override
  String get activeEmpty =>
      'No albums on. Switch one on below, or drag it here.';

  @override
  String get inactiveAlbums => 'Off';

  @override
  String get inactiveEmpty => 'No albums off.';

  @override
  String get editName => 'Rename';

  @override
  String get actionFailed => 'Something went wrong. Please try again.';

  @override
  String get noOtherAlbum => 'There\'s no other album to move to.';

  @override
  String movedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Moved $_temp0 to $name.';
  }

  @override
  String get moveDenied =>
      'Couldn\'t move them. Please allow it in the confirmation.';

  @override
  String get moveUnsupported =>
      'Moving between albums needs Android 11 or later.';

  @override
  String deleteItemsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get noTrashNote =>
      'This phone has no trash, so they are deleted right away.';

  @override
  String deletedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Deleted $_temp0.';
  }

  @override
  String trashedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Moved $_temp0 to the trash. You can restore them from your gallery app within 30 days.';
  }

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get loadFailed => 'Couldn\'t load the photos.';

  @override
  String get noPhotos => 'No photos yet.';

  @override
  String get moveToAlbum => 'Move';

  @override
  String get moveTargetTitle => 'Move to which album?';

  @override
  String get playInGallery => 'Please play videos in your gallery app.';

  @override
  String get switchCamera => 'Switch camera';

  @override
  String get albumList => 'Albums';

  @override
  String get createAlbumPrompt => 'Create an album';

  @override
  String get turnOnAlbumPrompt => 'Switch an album on';

  @override
  String get viewAlbumPhotos => 'View album photos';

  @override
  String get newAlbum => 'New album';

  @override
  String get takePicture => 'Shoot';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get modePhoto => 'Photo';

  @override
  String get modeVideo => 'Video';

  @override
  String get saveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get noCamera => 'No camera available.';

  @override
  String get cameraOpenFailed => 'Couldn\'t open the camera.';

  @override
  String get micDenied =>
      'No microphone permission, so videos are recorded without sound.';

  @override
  String get cameraNotReady => 'The camera isn\'t ready yet.';

  @override
  String get createAlbumFirst => 'Create an album first.';

  @override
  String get recordFailed => 'Couldn\'t start recording.';

  @override
  String get nameEmpty => 'Enter an album name.';

  @override
  String get nameDuplicate => 'An album with this name already exists.';

  @override
  String nameTooLong(int max, int maxWide) {
    return 'Album names can be up to $max letters ($maxWide Korean, Japanese or Chinese characters).';
  }

  @override
  String get nameInvalidChars => 'Names can\'t contain \\ / : * ? \" < > |';

  @override
  String get resizeSections => 'Resize the list of albums that are on';

  @override
  String get contactBody =>
      'Tell us about anything that bothers you or features you\'d like. We usually reply within 3 business days.';

  @override
  String get contactEmail => 'Email';

  @override
  String get copyEmail => 'Copy email address';

  @override
  String get emailCopied => 'Email address copied.';

  @override
  String get termsKoreanOnly => 'These terms are provided in Korean only.';

  @override
  String get docLoadFailed => 'Couldn\'t load the document.';

  @override
  String get premiumOriginalPrice => '₩9,800';

  @override
  String get saleBadge => '50% OFF';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get flashOff => 'Flash off';

  @override
  String get flashAuto => 'Flash auto';

  @override
  String get flashOn => 'Flash on';

  @override
  String get timerOff => 'Timer off';

  @override
  String timerSeconds(int seconds) {
    return 'Timer $seconds s';
  }

  @override
  String get cancelTimer => 'Cancel timer';

  @override
  String get gridLines => 'Grid';

  @override
  String zoomTo(String zoom) {
    return 'Zoom $zoom';
  }

  @override
  String get premiumOwned => 'Premium';

  @override
  String get purchaseDone => 'Premium is on. Thank you!';

  @override
  String get purchasePending =>
      'Premium turns on once the payment is confirmed.';

  @override
  String get purchaseFailed =>
      'The purchase did not go through. Please try again.';

  @override
  String get restoreDone => 'Purchase restored.';

  @override
  String get restoreNone => 'No purchase found for this Google account.';

  @override
  String get storeUnavailable =>
      'Can\'t reach the Play Store. Please try again later.';

  @override
  String get purchaseNotice =>
      'One-time payment through Google Play, no subscription. Once you use Premium features, cancellation may be limited.';

  @override
  String get iosMoveUnsupported => 'Photos cannot be moved from this album.';

  @override
  String get iosRenameDenied =>
      'Could not rename the Photos album. Check photo access in Settings.';

  @override
  String get iosDeleteWithPhotosBody =>
      'Photos move to Recently Deleted in Photos and disappear from other albums too.';

  @override
  String get iosStoreUnavailable =>
      'Can\'t reach the App Store. Please try again later.';

  @override
  String get iosPurchaseNotice =>
      'One-time payment through the App Store, no subscription. Cancellation may be limited after using Premium.';

  @override
  String iosTrashedItems(int count) {
    return 'Moved $count items to Recently Deleted in Photos.';
  }

  @override
  String iosDeletedAlbumTrashed(int count) {
    return 'Deleted the album and moved $count items to Recently Deleted.';
  }
}
