import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "QawalibFace")
    let channel = FlutterMethodChannel(name: "qawalib/face", binaryMessenger: registrar!.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "prepare" else { result(FlutterMethodNotImplemented); return }
      guard let args = call.arguments as? [String: Any], let data = args["bytes"] as? FlutterStandardTypedData else {
        result(FlutterError(code: "invalid_photo", message: "Missing photo data", details: nil)); return
      }
      let aspect = (args["aspect"] as? NSNumber)?.doubleValue ?? 1
      let character = args["character"] as? Bool ?? true
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          guard let image = qawalibDecodeImage(data.data) else { throw QawalibFaceError.decode }
          let prepared = try qawalibPrepareFace(image, aspect: CGFloat(aspect), character: character)
          guard let output = qawalibEncode(prepared.image) else { throw QawalibFaceError.render }
          DispatchQueue.main.async {
            result(["bytes": FlutterStandardTypedData(bytes: output), "detected": prepared.detected,
                    "aligned": prepared.landmarksAligned, "warning": prepared.warning ?? ""])
          }
        } catch {
          DispatchQueue.main.async { result(FlutterError(code: "face_processing", message: "Could not read this image", details: nil)) }
        }
      }
    }
  }
}
