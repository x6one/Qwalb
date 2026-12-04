import Flutter
import UIKit
import Vision
import CoreImage

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "QawalibFace")
    let channel = FlutterMethodChannel(name: "qawalib/face", binaryMessenger: registrar!.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "prepare", let data = call.arguments as? FlutterStandardTypedData else {
        result(FlutterMethodNotImplemented); return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          guard let source = UIImage(data: data.data) else { throw FaceError.image }
          // UIKit normalizes EXIF orientation when drawing the UIImage.
          let format = UIGraphicsImageRendererFormat()
          format.scale = 1
          let upright = UIGraphicsImageRenderer(size: source.size, format: format).image { _ in
            source.draw(in: CGRect(origin: .zero, size: source.size))
          }
          guard let image = upright.cgImage else { throw FaceError.image }
          let request = VNDetectFaceRectanglesRequest()
          try VNImageRequestHandler(cgImage: image).perform([request])
          let face = request.results?.max { $0.boundingBox.width * $0.boundingBox.height < $1.boundingBox.width * $1.boundingBox.height }
          let width = CGFloat(image.width), height = CGFloat(image.height)
          var crop: CGRect
          if let box = face?.boundingBox {
            crop = CGRect(x: box.minX * width, y: (1-box.maxY)*height,
                          width: box.width*width, height: box.height*height)
            crop = crop.insetBy(dx: -crop.width*0.30, dy: -crop.height*0.35)
          } else {
            let side = min(width,height)
            crop = CGRect(x:(width-side)/2,y:(height-side)/2,width:side,height:side)
          }
          crop = crop.intersection(CGRect(x:0,y:0,width:width,height:height)).integral
          guard let clipped = image.cropping(to: crop),
                let output = Self.paperPhoto(clipped) else { throw FaceError.image }
          DispatchQueue.main.async {
            result(["bytes":FlutterStandardTypedData(bytes:output),"detected":face != nil])
          }
        } catch {
          DispatchQueue.main.async { result(FlutterError(code:"face_processing",message:"Could not prepare this photo",details:nil)) }
        }
      }
    }
  }
}

private extension AppDelegate {
  static func paperPhoto(_ image: CGImage) -> Data? {
    let input=CIImage(cgImage:image)
    let adjusted=input.applyingFilter("CIColorControls",parameters:[kCIInputSaturationKey:0.96,kCIInputBrightnessKey:0.025,kCIInputContrastKey:0.98])
    guard let result=CIContext().createCGImage(adjusted,from:input.extent) else { return nil }
    return UIImage(cgImage:result).jpegData(compressionQuality:0.95)
  }
}
private enum FaceError: Error { case image }
