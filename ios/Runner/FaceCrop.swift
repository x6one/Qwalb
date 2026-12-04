import Foundation
import CoreGraphics
import CoreImage
import ImageIO
import Vision

struct QawalibPreparedFace {
  let image: CGImage
  let detected: Bool
  let landmarksAligned: Bool
  let warning: String?
  let eyeCenter: CGPoint?
  let mouthCenter: CGPoint?
  let selectedFaceBounds: CGRect?
}

private let faceContext = CIContext(options: [.cacheIntermediates: false])

// Core Image applies EXIF before Vision and before any crop coordinates are used.
func qawalibDecodeImage(_ data: Data) -> CGImage? {
  guard let image = CIImage(data: data, options: [.applyOrientationProperty: true]) else { return nil }
  return faceContext.createCGImage(image, from: image.extent)
}

func qawalibEncode(_ image: CGImage, type: String = "public.jpeg") -> Data? {
  let data = NSMutableData()
  guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, type as CFString, 1, nil) else { return nil }
  CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.96] as CFDictionary)
  guard CGImageDestinationFinalize(destination) else { return nil }
  return data as Data
}

private func landmarkCenter(_ region: VNFaceLandmarkRegion2D?, face: CGRect, width: CGFloat, height: CGFloat) -> CGPoint? {
  guard let region = region, region.pointCount > 0 else { return nil }
  let points = region.normalizedPoints
  let center = points.reduce(CGPoint.zero) { sum, point in
    CGPoint(x: sum.x + CGFloat(point.x), y: sum.y + CGFloat(point.y))
  }
  return CGPoint(x: (face.minX + center.x / CGFloat(points.count) * face.width) * width,
                 y: (face.minY + center.y / CGFloat(points.count) * face.height) * height)
}

// The output aspect equals the actual opening, so screen/PDF need no second crop.
func qawalibPrepareFace(_ sourceImage: CGImage, aspect: CGFloat, character: Bool) throws -> QawalibPreparedFace {
  let aspect = min(3, max(0.3, aspect.isFinite ? aspect : 1))
  let outputWidth: CGFloat = 800
  let outputHeight = (outputWidth / aspect).rounded()
  let canvas = CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight)
  let detection = qawalibDetectOrientation(sourceImage)
  let image = detection.image
  let observations = detection.faces
  let width = CGFloat(image.width), height = CGFloat(image.height)
  let input = CIImage(cgImage: image)
  let face = observations.max { $0.boundingBox.width * $0.boundingBox.height < $1.boundingBox.width * $1.boundingBox.height }
  var transform: CGAffineTransform
  var eye: CGPoint?
  var mouth: CGPoint?
  var aligned = false
  var warning: String?
  if let face = face {
    let box = face.boundingBox
    let left = landmarkCenter(face.landmarks?.leftEye, face: box, width: width, height: height)
    let right = landmarkCenter(face.landmarks?.rightEye, face: box, width: width, height: height)
    mouth = landmarkCenter(face.landmarks?.outerLips, face: box, width: width, height: height)
    if let left = left, let right = right {
      let first = left.x < right.x ? left : right
      let last = left.x < right.x ? right : left
      let span = hypot(last.x-first.x, last.y-first.y)
      if span > box.width*width*0.12 {
        let center = CGPoint(x: (first.x+last.x)/2, y: (first.y+last.y)/2)
        let angle = atan2(last.y-first.y, last.x-first.x)
        let targetSpan = outputWidth * (character ? 0.42 : 0.34)
        let scaleX = targetSpan / span
        var scaleY = scaleX
        if character, let mouth = mouth {
          let rotatedMouth = mouth.applying(CGAffineTransform(translationX: -center.x, y: -center.y)
            .concatenating(CGAffineTransform(rotationAngle: -angle)))
          if -rotatedMouth.y > span*0.15 {
            let fitted = outputHeight*0.36 / -rotatedMouth.y
            // Limit facial proportion correction to 12%; never invent facial detail.
            scaleY = min(scaleX*1.12, max(scaleX*0.88, fitted))
          }
        }
        transform = CGAffineTransform(translationX: -center.x, y: -center.y)
          .concatenating(CGAffineTransform(rotationAngle: -angle))
          .concatenating(CGAffineTransform(scaleX: scaleX, y: scaleY))
          .concatenating(CGAffineTransform(translationX: outputWidth*0.5, y: outputHeight*0.62))
        eye = center.applying(transform)
        mouth = mouth?.applying(transform)
        aligned = true
      } else { transform = faceBoxTransform(box, width: width, height: height, canvas: canvas) }
    } else { transform = faceBoxTransform(box, width: width, height: height, canvas: canvas) }
    if observations.count > 1 { warning = "اختير أكبر وجه في الصورة تلقائيًا." }
    if face.boundingBox.width*width < 100 { warning = "دقة الوجه منخفضة؛ تم تركيبه تلقائيًا، راجع وضوح الصورة." }
    if !aligned || abs(face.yaw?.doubleValue ?? 0) > 0.6 {
      warning = "الوجه جانبي أو معالمه غير واضحة؛ تم التركيب تلقائيًا، راجع المعاينة."
    }
  } else {
    let scale = max(outputWidth/width, outputHeight/height)
    transform = CGAffineTransform(translationX: -width/2, y: -height/2)
      .concatenating(CGAffineTransform(scaleX: scale, y: scale))
      .concatenating(CGAffineTransform(translationX: outputWidth/2, y: outputHeight/2))
    warning = "لم يُكتشف وجه؛ استُخدم قص مركزي تلقائي. راجع المعاينة."
  }
  let rendered = input.clampedToExtent().transformed(by: transform).cropped(to: canvas)
    .applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 0.96, kCIInputBrightnessKey: 0.02, kCIInputContrastKey: 0.98])
  guard let output = faceContext.createCGImage(rendered.composited(over: CIImage(color: CIColor(red: 1, green: 1, blue: 1)).cropped(to: canvas)), from: canvas) else { throw QawalibFaceError.render }
  return QawalibPreparedFace(image: output, detected: face != nil, landmarksAligned: aligned,
    warning: warning, eyeCenter: eye, mouthCenter: mouth, selectedFaceBounds: face?.boundingBox)
}

private func faceBoxTransform(_ box: CGRect, width: CGFloat, height: CGFloat, canvas: CGRect) -> CGAffineTransform {
  let scale = max(canvas.width/(box.width*width*1.04), canvas.height/(box.height*height*1.12))
  return CGAffineTransform(translationX: -box.midX*width, y: -box.midY*height)
    .concatenating(CGAffineTransform(scaleX: scale, y: scale))
    .concatenating(CGAffineTransform(translationX: canvas.midX, y: canvas.midY))
}

enum QawalibFaceError: Error { case decode, render }

private func qawalibDetectOrientation(_ original: CGImage) -> (image: CGImage, faces: [VNFaceObservation]) {
  let orientations: [CGImagePropertyOrientation] = [.up, .right, .left, .down]
  for orientation in orientations {
    let candidate: CGImage
    if orientation == .up { candidate=original }
    else {
      let rotated=CIImage(cgImage:original).oriented(orientation)
      guard let image=faceContext.createCGImage(rotated,from:rotated.extent) else { continue }
      candidate=image
    }
    let request=VNDetectFaceLandmarksRequest()
    do { try VNImageRequestHandler(cgImage:candidate).perform([request]) } catch { continue }
    let width=CGFloat(candidate.width), height=CGFloat(candidate.height)
    let faces=(request.results ?? []).filter { face in
      guard let left=landmarkCenter(face.landmarks?.leftEye,face:face.boundingBox,width:width,height:height),
            let right=landmarkCenter(face.landmarks?.rightEye,face:face.boundingBox,width:width,height:height),
            let mouth=landmarkCenter(face.landmarks?.outerLips,face:face.boundingBox,width:width,height:height) else {
        return abs(face.roll?.doubleValue ?? 0)<1.4
      }
      return mouth.y < (left.y+right.y)/2
    }
    if !faces.isEmpty { return(candidate,faces) }
  }
  return(original,[])
}
