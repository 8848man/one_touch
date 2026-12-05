// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => '폴더쏙';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get back => '戻る';

  @override
  String get settings => '設定';

  @override
  String get retry => 'もう一度試す';

  @override
  String get permTitle => 'はじめるには権限が必要です';

  @override
  String get permCamera => 'カメラ';

  @override
  String get permCameraBody => '写真と動画を撮影します。';

  @override
  String get permMedia => '写真と動画';

  @override
  String get permMediaBody => '撮った写真を選んだアルバムにすぐ保存し、既存のアルバムを読み込みます。';

  @override
  String get permMic => 'マイク（任意）';

  @override
  String get permMicBody => '初めて動画モードにしたときに確認します。許可しない場合は音声なしで録画されます。';

  @override
  String get permDenied => '権限が許可されませんでした。もう一度試すか、設定から許可してください。';

  @override
  String get permAllowStart => '許可してはじめる';

  @override
  String get openSettings => '設定を開く';

  @override
  String get paymentNotReady => '決済機能はまだ準備中です。';

  @override
  String get paymentTitle => 'プレミアムにアップグレード';

  @override
  String freeLimitShort(int limit) {
    return '無料版でオンにできるアルバムは$limit個までです。';
  }

  @override
  String get benefitUnlimited => 'オンにできるアルバム数が無制限';

  @override
  String get benefitAllChips => 'すべてのアルバムをカメラ画面からすぐ選択';

  @override
  String get premium => 'プレミアム';

  @override
  String get premiumPrice => '₩4,900';

  @override
  String get payNow => '購入する';

  @override
  String get restorePurchase => '購入を復元';

  @override
  String get plansTitle => 'プランのご案内';

  @override
  String get planFree => '無料';

  @override
  String planFreeBody(int limit) {
    return 'アルバムを$limit個までオンにして使えます。';
  }

  @override
  String get planPremiumBody => 'オンにできるアルバム数に制限がありません。\n1回の購入でずっと使えます（定期課金なし）。';

  @override
  String get startPremium => 'プレミアムをはじめる';

  @override
  String get settingsPlanSection => 'プラン';

  @override
  String get premiumTrialActive => 'プレミアム体験中';

  @override
  String freePlanSummary(int limit) {
    return '無料・アルバム$limit個までオン';
  }

  @override
  String get premiumTrial => 'プレミアム体験（テスト）';

  @override
  String get premiumTrialBody => '購入せずにアルバム数の制限を解除します';

  @override
  String get settingsDisplaySection => '表示';

  @override
  String get fontSize => '文字サイズ';

  @override
  String get fontSizeSmall => '小';

  @override
  String get fontSizeNormal => '標準';

  @override
  String get fontSizeLarge => '大';

  @override
  String get fontSizeXLarge => '特大';

  @override
  String get fontSizeNote => 'スマートフォンの文字サイズ設定に掛け合わせて適用されます。';

  @override
  String get fontSizePreview => 'プレビュー：旅行アルバムに写真を保存しました。';

  @override
  String get language => '言語';

  @override
  String get languageSystem => '端末の設定に従う';

  @override
  String get settingsAppSection => 'アプリ';

  @override
  String get appInfo => 'アプリ情報';

  @override
  String get terms => '利用規約';

  @override
  String get contact => 'お問い合わせ';

  @override
  String get dataNotice => 'データについて';

  @override
  String get newAlbumTitle => '新しいアルバムを追加';

  @override
  String get albumNameHint => 'アルバム名';

  @override
  String get freeLimitTitle => '購入が必要です';

  @override
  String freeLimitBody(int limit) {
    return '無料版でオンにできるアルバムは$limit個までです。ほかのアルバムをオフにするか、プランをご確認ください。';
  }

  @override
  String get viewPremium => 'プレミアムを見る';

  @override
  String get deleteAlbumTitle => 'アルバムを削除';

  @override
  String deleteAlbumConfirm(String name) {
    return 'アルバム「$name」を削除しますか？';
  }

  @override
  String get albumHasNoPhotos => 'このアルバムには写真がありません。';

  @override
  String deleteHow(String name) {
    return 'アルバム「$name」をどのように削除しますか？';
  }

  @override
  String get removeFromAppOnly => 'アプリから外すだけ';

  @override
  String get removeFromAppOnlyBody => '端末に保存された写真はそのまま残ります。';

  @override
  String deleteWithPhotos(int count) {
    return '写真も削除（$count件）';
  }

  @override
  String get deleteWithPhotosBody => '写真・動画はゴミ箱に移動し、30日後に完全に削除されます。';

  @override
  String get deleteSureTitle => '本当に削除しますか？';

  @override
  String deleteSystemCount(int count) {
    return '写真・動画$count件がゴミ箱に移動します。';
  }

  @override
  String deleteSystemNote(String name) {
    return '「$name」は端末のカメラやほかのアプリが使うフォルダです。そのアプリからも写真が消えます。';
  }

  @override
  String get deletePhotosTitle => '写真を削除';

  @override
  String noTrashDelete(int count) {
    return 'この端末にはゴミ箱がないため、写真・動画$count件がすぐに削除されます。';
  }

  @override
  String get deleteFailed => '写真を削除できませんでした。もう一度お試しください。';

  @override
  String get deleteCanceled => '削除をキャンセルしました。';

  @override
  String deletedAlbumAndPhotos(int count) {
    return 'アルバムと写真$count件を削除しました。';
  }

  @override
  String deletedAlbumTrashed(int count) {
    return 'アルバムを削除し、写真$count件をゴミ箱に移動しました。';
  }

  @override
  String get renameNameOnly => 'この端末ではアプリ内の名前だけが変わります。ギャラリーのフォルダ名はそのままです。';

  @override
  String get renameDenied => 'ギャラリーのフォルダ名を変更できませんでした。確認画面で許可してください。';

  @override
  String get albumListTitle => 'アルバム一覧';

  @override
  String get noAlbums => 'まだアルバムがありません。';

  @override
  String get activeAlbums => 'オンのアルバム';

  @override
  String get activeEmpty => 'オンのアルバムがありません。下でスイッチをオンにするか、ここへドラッグしてください。';

  @override
  String get inactiveAlbums => 'オフのアルバム';

  @override
  String get inactiveEmpty => 'オフのアルバムはありません。';

  @override
  String get editName => '名前を編集';

  @override
  String get actionFailed => '処理できませんでした。もう一度お試しください。';

  @override
  String get noOtherAlbum => '移動先のアルバムがありません。';

  @override
  String movedTo(int count, String name) {
    return '$count件を「$name」に移動しました。';
  }

  @override
  String get moveDenied => '移動できませんでした。確認画面で許可してください。';

  @override
  String get moveUnsupported => 'この端末（Android 10以下）ではアルバム間の移動に対応していません。';

  @override
  String deleteItemsConfirm(int count) {
    return '$count件を削除しますか？';
  }

  @override
  String get noTrashNote => 'この端末にはゴミ箱がないため、すぐに削除されます。';

  @override
  String deletedItems(int count) {
    return '$count件を削除しました。';
  }

  @override
  String trashedItems(int count) {
    return '$count件をゴミ箱に移動しました。30日以内ならギャラリーアプリから復元できます。';
  }

  @override
  String get cancelSelection => '選択を解除';

  @override
  String selectedCount(int count) {
    return '$count件を選択';
  }

  @override
  String get selectAll => 'すべて選択';

  @override
  String get deselectAll => '選択を解除';

  @override
  String get loadFailed => '写真を読み込めませんでした。';

  @override
  String get noPhotos => 'まだ写真がありません。';

  @override
  String get moveToAlbum => 'アルバムを移動';

  @override
  String get moveTargetTitle => 'どのアルバムに移動しますか？';

  @override
  String get playInGallery => '動画はギャラリーアプリで再生してください。';

  @override
  String get switchCamera => 'カメラを切り替え';

  @override
  String get albumList => 'アルバム一覧';

  @override
  String get createAlbumPrompt => 'アルバムを作成してください';

  @override
  String get turnOnAlbumPrompt => '表示するアルバムをオンにしてください';

  @override
  String get viewAlbumPhotos => 'アルバムの写真を見る';

  @override
  String get newAlbum => '新しいアルバム';

  @override
  String get takePicture => '撮影';

  @override
  String get stopRecording => '録画を停止';

  @override
  String get modePhoto => '写真';

  @override
  String get modeVideo => '動画';

  @override
  String get saveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get noCamera => '使用できるカメラがありません。';

  @override
  String get cameraOpenFailed => 'カメラを起動できません。';

  @override
  String get micDenied => 'マイクの権限がないため、音声なしで録画されます。';

  @override
  String get cameraNotReady => 'カメラの準備ができていません。';

  @override
  String get createAlbumFirst => '先にアルバムを作成してください。';

  @override
  String get recordFailed => '録画を開始できません。';

  @override
  String get nameEmpty => 'アルバム名を入力してください。';

  @override
  String get nameDuplicate => '同じ名前のアルバムがすでにあります。';

  @override
  String nameTooLong(int max, int maxWide) {
    return 'アルバム名は半角$max文字(全角$maxWide文字)までです。';
  }

  @override
  String get nameInvalidChars => '名前に \\ / : * ? \" < > | は使えません。';

  @override
  String get resizeSections => 'オンのアルバム一覧のサイズを調整';

  @override
  String get contactBody => 'ご不便な点やほしい機能があればお知らせください。通常3営業日以内に返信します。';

  @override
  String get contactEmail => 'メールアドレス';

  @override
  String get copyEmail => 'メールアドレスをコピー';

  @override
  String get emailCopied => 'メールアドレスをコピーしました。';

  @override
  String get termsKoreanOnly => 'この利用規約は韓国語でのみ提供しています。';

  @override
  String get docLoadFailed => '文書を読み込めませんでした。';

  @override
  String get premiumOriginalPrice => '₩9,800';

  @override
  String get saleBadge => '50%オフ';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get flashOff => 'フラッシュ オフ';

  @override
  String get flashAuto => 'フラッシュ 自動';

  @override
  String get flashOn => 'フラッシュ オン';

  @override
  String get timerOff => 'タイマー オフ';

  @override
  String timerSeconds(int seconds) {
    return 'タイマー $seconds秒';
  }

  @override
  String get cancelTimer => 'タイマーを取り消す';

  @override
  String get gridLines => 'グリッド';

  @override
  String zoomTo(String zoom) {
    return 'ズーム $zoom';
  }

  @override
  String get premiumOwned => 'プレミアム利用中';

  @override
  String get purchaseDone => 'プレミアムが有効になりました。ありがとうございます！';

  @override
  String get purchasePending => '支払いが確認されるとプレミアムが有効になります。';

  @override
  String get purchaseFailed => '購入できませんでした。もう一度お試しください。';

  @override
  String get restoreDone => '購入を復元しました。';

  @override
  String get restoreNone => 'このGoogleアカウントに購入履歴はありません。';

  @override
  String get storeUnavailable => 'Playストアに接続できません。しばらくしてからお試しください。';

  @override
  String get purchaseNotice =>
      'Google Playでの1回払いで、定期課金はありません。購入後にプレミアム機能を使うと、申込みの撤回が制限される場合があります。';

  @override
  String get iosMoveUnsupported => 'このアルバムから写真を移動できません。';

  @override
  String get iosRenameDenied => '写真アプリのアルバム名を変更できませんでした。写真へのアクセス権を確認してください。';

  @override
  String get iosDeleteWithPhotosBody => '写真アプリの「最近削除した項目」に移動し、ほかのアルバムからも消えます。';

  @override
  String get iosStoreUnavailable => 'App Storeに接続できません。しばらくしてからお試しください。';

  @override
  String get iosPurchaseNotice =>
      'App Storeでの1回払いで、定期課金はありません。プレミアム利用後はキャンセルが制限される場合があります。';

  @override
  String iosTrashedItems(int count) {
    return '$count件を写真アプリの「最近削除した項目」に移動しました。';
  }

  @override
  String iosDeletedAlbumTrashed(int count) {
    return 'アルバムを削除し、$count件を「最近削除した項目」に移動しました。';
  }
}
