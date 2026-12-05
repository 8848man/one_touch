import Flutter
import Photos
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    guard let controller = window?.rootViewController as? FlutterViewController else {
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    let channel = FlutterMethodChannel(
      name: "folderssok/photo_albums",
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "rename":
        guard let id = args["id"] as? String,
              let name = args["name"] as? String,
              let album = self.album(id), album.canPerform(.rename) else {
          result(false)
          return
        }
        self.change(result) {
          PHAssetCollectionChangeRequest(for: album)?.title = name
        }
      case "save":
        guard let id = args["albumId"] as? String,
              let path = args["path"] as? String,
              let video = args["video"] as? Bool,
              let album = self.album(id), album.canPerform(.addContent),
              FileManager.default.fileExists(atPath: path) else {
          result(false)
          return
        }
        self.change(result) {
          guard let albumRequest = PHAssetCollectionChangeRequest(for: album) else { return }
          let assetRequest = PHAssetCreationRequest.forAsset()
          assetRequest.addResource(
            with: video ? .video : .photo,
            fileURL: URL(fileURLWithPath: path),
            options: nil
          )
          if let placeholder = assetRequest.placeholderForCreatedAsset {
            albumRequest.addAssets([placeholder] as NSArray)
          }
        }
      case "move":
        guard let sourceId = args["sourceId"] as? String,
              let targetId = args["targetId"] as? String,
              let ids = args["assetIds"] as? [String],
              let source = self.album(sourceId), source.canPerform(.removeContent),
              let target = self.album(targetId), target.canPerform(.addContent) else {
          result(false)
          return
        }
        let assets = PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil)
        guard assets.count == ids.count else {
          result(false)
          return
        }
        self.change(result) {
          guard let sourceRequest = PHAssetCollectionChangeRequest(
                  for: source, assets: PHAsset.fetchAssets(in: source, options: nil)),
                let targetRequest = PHAssetCollectionChangeRequest(for: target) else { return }
          targetRequest.addAssets(assets)
          sourceRequest.removeAssets(assets)
        }
      case "deleteAlbum":
        guard let id = args["id"] as? String,
              let album = self.album(id), album.canPerform(.delete) else {
          result(false)
          return
        }
        self.change(result) {
          PHAssetCollectionChangeRequest.deleteAssetCollections([album] as NSArray)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func album(_ id: String) -> PHAssetCollection? {
    PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
  }

  private func change(_ result: @escaping FlutterResult, _ block: @escaping () -> Void) {
    PHPhotoLibrary.shared().performChanges(block) { success, error in
      DispatchQueue.main.async {
        if let error = error {
          result(FlutterError(code: "photo_change_failed", message: error.localizedDescription, details: nil))
        } else {
          result(success)
        }
      }
    }
  }
}
