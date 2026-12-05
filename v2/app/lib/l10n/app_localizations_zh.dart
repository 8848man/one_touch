// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => '폴더쏙';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String get back => '返回';

  @override
  String get settings => '设置';

  @override
  String get retry => '重试';

  @override
  String get permTitle => '开始使用前需要以下权限';

  @override
  String get permCamera => '相机';

  @override
  String get permCameraBody => '用于拍摄照片和视频。';

  @override
  String get permMedia => '照片和视频';

  @override
  String get permMediaBody => '用于把拍摄内容直接保存到所选相册，并读取已有相册。';

  @override
  String get permMic => '麦克风（可选）';

  @override
  String get permMicBody => '首次切换到视频模式时询问。不允许则录制无声视频。';

  @override
  String get permDenied => '未获得权限。请重试，或在设置中手动允许。';

  @override
  String get permAllowStart => '允许并开始';

  @override
  String get openSettings => '打开设置';

  @override
  String get paymentNotReady => '支付功能尚在准备中。';

  @override
  String get paymentTitle => '升级到高级版';

  @override
  String freeLimitShort(int limit) {
    return '免费版最多可开启 $limit 个相册。';
  }

  @override
  String get benefitUnlimited => '开启的相册数量不受限制';

  @override
  String get benefitAllChips => '在相机界面直接选择任意相册';

  @override
  String get premium => '高级版';

  @override
  String get premiumPrice => '₩4,900';

  @override
  String get payNow => '购买';

  @override
  String get restorePurchase => '恢复购买';

  @override
  String get plansTitle => '套餐说明';

  @override
  String get planFree => '免费版';

  @override
  String planFreeBody(int limit) {
    return '最多可开启 $limit 个相册。';
  }

  @override
  String get planPremiumBody => '开启的相册数量不受限制。\n一次购买，长期使用（无订阅）。';

  @override
  String get startPremium => '开通高级版';

  @override
  String get settingsPlanSection => '套餐';

  @override
  String get premiumTrialActive => '高级版体验中';

  @override
  String freePlanSummary(int limit) {
    return '免费版 · 最多开启 $limit 个相册';
  }

  @override
  String get premiumTrial => '高级版体验（测试）';

  @override
  String get premiumTrialBody => '无需付费即可解除相册数量限制';

  @override
  String get settingsDisplaySection => '显示';

  @override
  String get fontSize => '字体大小';

  @override
  String get fontSizeSmall => '小';

  @override
  String get fontSizeNormal => '标准';

  @override
  String get fontSizeLarge => '大';

  @override
  String get fontSizeXLarge => '特大';

  @override
  String get fontSizeNote => '在手机字体大小设置的基础上调整。';

  @override
  String get fontSizePreview => '预览：照片已保存到旅行相册。';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随手机设置';

  @override
  String get settingsAppSection => '应用';

  @override
  String get appInfo => '关于';

  @override
  String get terms => '使用条款';

  @override
  String get contact => '联系我们';

  @override
  String get dataNotice => '数据说明';

  @override
  String get newAlbumTitle => '新建相册';

  @override
  String get albumNameHint => '相册名称';

  @override
  String get freeLimitTitle => '需要升级';

  @override
  String freeLimitBody(int limit) {
    return '免费版最多可开启 $limit 个相册。请关闭其他相册，或查看套餐。';
  }

  @override
  String get viewPremium => '查看高级版';

  @override
  String get deleteAlbumTitle => '删除相册';

  @override
  String deleteAlbumConfirm(String name) {
    return '要删除相册“$name”吗？';
  }

  @override
  String get albumHasNoPhotos => '此相册中没有照片。';

  @override
  String deleteHow(String name) {
    return '要如何删除相册“$name”？';
  }

  @override
  String get removeFromAppOnly => '仅从应用中移除';

  @override
  String get removeFromAppOnlyBody => '手机中的照片会保留。';

  @override
  String deleteWithPhotos(int count) {
    return '连同照片一起删除（$count 项）';
  }

  @override
  String get deleteWithPhotosBody => '照片和视频将移至回收站，30 天后彻底删除。';

  @override
  String get deleteSureTitle => '确定要删除吗？';

  @override
  String deleteSystemCount(int count) {
    return '$count 张照片和视频将移至回收站。';
  }

  @override
  String deleteSystemNote(String name) {
    return '“$name”是手机相机或其他应用使用的文件夹，照片也会从那些应用中消失。';
  }

  @override
  String get deletePhotosTitle => '删除照片';

  @override
  String noTrashDelete(int count) {
    return '此手机没有回收站，$count 张照片和视频将被立即删除。';
  }

  @override
  String get deleteFailed => '无法删除照片，请重试。';

  @override
  String get deleteCanceled => '已取消删除。';

  @override
  String deletedAlbumAndPhotos(int count) {
    return '已删除相册和 $count 张照片。';
  }

  @override
  String deletedAlbumTrashed(int count) {
    return '已删除相册，并将 $count 张照片移至回收站。';
  }

  @override
  String get renameNameOnly => '在此手机上只会更改应用内的名称，图库文件夹名称保持不变。';

  @override
  String get renameDenied => '无法重命名图库文件夹，请在确认窗口中允许。';

  @override
  String get albumListTitle => '相册列表';

  @override
  String get noAlbums => '还没有相册。';

  @override
  String get activeAlbums => '已开启';

  @override
  String get activeEmpty => '没有已开启的相册。请在下方打开开关，或拖到这里。';

  @override
  String get inactiveAlbums => '已关闭';

  @override
  String get inactiveEmpty => '没有已关闭的相册。';

  @override
  String get editName => '重命名';

  @override
  String get actionFailed => '操作失败，请重试。';

  @override
  String get noOtherAlbum => '没有可移动到的其他相册。';

  @override
  String movedTo(int count, String name) {
    return '已将 $count 项移至“$name”。';
  }

  @override
  String get moveDenied => '无法移动，请在确认窗口中允许。';

  @override
  String get moveUnsupported => '此手机（Android 10 及以下）不支持在相册间移动。';

  @override
  String deleteItemsConfirm(int count) {
    return '要删除 $count 项吗？';
  }

  @override
  String get noTrashNote => '此手机没有回收站，将被立即删除。';

  @override
  String deletedItems(int count) {
    return '已删除 $count 项。';
  }

  @override
  String trashedItems(int count) {
    return '已将 $count 项移至回收站，30 天内可在图库应用中恢复。';
  }

  @override
  String get cancelSelection => '取消选择';

  @override
  String selectedCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String get selectAll => '全选';

  @override
  String get deselectAll => '取消全选';

  @override
  String get loadFailed => '无法加载照片。';

  @override
  String get noPhotos => '还没有照片。';

  @override
  String get moveToAlbum => '移动';

  @override
  String get moveTargetTitle => '要移动到哪个相册？';

  @override
  String get playInGallery => '请在图库应用中播放视频。';

  @override
  String get switchCamera => '切换摄像头';

  @override
  String get albumList => '相册列表';

  @override
  String get createAlbumPrompt => '请创建相册';

  @override
  String get turnOnAlbumPrompt => '请开启要显示的相册';

  @override
  String get viewAlbumPhotos => '查看相册照片';

  @override
  String get newAlbum => '新建相册';

  @override
  String get takePicture => '拍摄';

  @override
  String get stopRecording => '停止录制';

  @override
  String get modePhoto => '照片';

  @override
  String get modeVideo => '视频';

  @override
  String get saveFailed => '保存失败，请重试。';

  @override
  String get noCamera => '没有可用的相机。';

  @override
  String get cameraOpenFailed => '无法打开相机。';

  @override
  String get micDenied => '没有麦克风权限，将录制无声视频。';

  @override
  String get cameraNotReady => '相机尚未就绪。';

  @override
  String get createAlbumFirst => '请先创建相册。';

  @override
  String get recordFailed => '无法开始录制。';

  @override
  String get nameEmpty => '请输入相册名称。';

  @override
  String get nameDuplicate => '已存在同名相册。';

  @override
  String nameTooLong(int max, int maxWide) {
    return '相册名称最多 $max 个英文字符或 $maxWide 个中文字符。';
  }

  @override
  String get nameInvalidChars => '名称中不能包含 \\ / : * ? \" < > |';

  @override
  String get resizeSections => '调整已开启相册列表的大小';

  @override
  String get contactBody => '如有不便之处或希望增加的功能，请告诉我们。我们通常会在 3 个工作日内回复。';

  @override
  String get contactEmail => '邮箱地址';

  @override
  String get copyEmail => '复制邮箱地址';

  @override
  String get emailCopied => '已复制邮箱地址。';

  @override
  String get termsKoreanOnly => '本使用条款仅提供韩文版本。';

  @override
  String get docLoadFailed => '无法加载文档。';

  @override
  String get premiumOriginalPrice => '₩9,800';

  @override
  String get saleBadge => '5折';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get flashOff => '闪光灯 关';

  @override
  String get flashAuto => '闪光灯 自动';

  @override
  String get flashOn => '闪光灯 开';

  @override
  String get timerOff => '定时器 关';

  @override
  String timerSeconds(int seconds) {
    return '定时 $seconds 秒';
  }

  @override
  String get cancelTimer => '取消定时';

  @override
  String get gridLines => '网格';

  @override
  String zoomTo(String zoom) {
    return '变焦 $zoom';
  }

  @override
  String get premiumOwned => '高级版已开通';

  @override
  String get purchaseDone => '高级版已开通，谢谢！';

  @override
  String get purchasePending => '付款确认后将开通高级版。';

  @override
  String get purchaseFailed => '购买未完成，请重试。';

  @override
  String get restoreDone => '已恢复购买。';

  @override
  String get restoreNone => '此 Google 账号没有购买记录。';

  @override
  String get storeUnavailable => '无法连接 Play 商店，请稍后再试。';

  @override
  String get purchaseNotice => '通过 Google Play 一次性付款，无订阅。购买后使用高级版功能，可能无法撤销购买。';

  @override
  String get iosMoveUnsupported => '无法从此相册移动照片。';

  @override
  String get iosRenameDenied => '无法重命名照片应用中的相册，请检查照片访问权限。';

  @override
  String get iosDeleteWithPhotosBody => '照片将移至照片应用的“最近删除”，也会从其他相册中消失。';

  @override
  String get iosStoreUnavailable => '无法连接 App Store，请稍后重试。';

  @override
  String get iosPurchaseNotice => '通过 App Store 一次性付款，无订阅。使用高级版后可能无法取消购买。';

  @override
  String iosTrashedItems(int count) {
    return '已将 $count 项移至照片应用的“最近删除”。';
  }

  @override
  String iosDeletedAlbumTrashed(int count) {
    return '已删除相册，并将 $count 项移至“最近删除”。';
  }
}
