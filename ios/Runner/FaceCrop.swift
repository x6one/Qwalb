import Foundation

// Vision rectangles have a bottom-left normalized origin; image crops use pixels.
func qawalibFaceCrop(_ boxes: [CGRect], width: CGFloat, height: CGFloat) -> (rect: CGRect, detected: Bool) {
  let largest = boxes.max { $0.width * $0.height < $1.width * $1.height }
  let canvas = CGRect(x: 0, y: 0, width: width, height: height)
  guard let face = largest else {
    let side = min(width, height)
    return (CGRect(x: (width-side)/2, y: (height-side)/2, width: side, height: side), false)
  }
  var crop = CGRect(x: face.minX*width, y: (1-face.maxY)*height, width: face.width*width, height: face.height*height)
  crop = crop.insetBy(dx: -crop.width*0.04, dy: -crop.height*0.08)
  return (crop.intersection(canvas).integral, true)
}
