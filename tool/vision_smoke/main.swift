import Foundation
import Vision
import ImageIO

let url = URL(fileURLWithPath: CommandLine.arguments[1])
guard let source = CGImageSourceCreateWithURL(url as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("fixture missing") }
let request = VNDetectFaceRectanglesRequest()
try VNImageRequestHandler(cgImage: image).perform([request])
let boxes = (request.results ?? []).map { $0.boundingBox }
let width = CGFloat(image.width), height = CGFloat(image.height)
let result = qawalibFaceCrop(boxes, width: width, height: height)
precondition(result.detected, "Vision must detect the generated fixture")
let face = boxes.max { $0.width*$0.height < $1.width*$1.height }!
precondition(face.width*width/result.rect.width > 0.8, "Face must fill the aperture, not include a shoulder portrait")
precondition(face.height*height/result.rect.height > 0.8)
let x = face.midX*width-result.rect.minX
let y = (1-face.midY)*height-result.rect.minY
precondition(abs(x/result.rect.width-0.5)<0.1 && abs(y/result.rect.height-0.5)<0.1)
let multiple=qawalibFaceCrop([CGRect(x:0.1,y:0.1,width:0.1,height:0.1),face],width:width,height:height)
precondition(multiple.rect == result.rect)
let empty=qawalibFaceCrop([],width:width,height:height)
precondition(!empty.detected && empty.rect.midX == width/2 && empty.rect.midY == height/2)
print("Vision generated fixture: largest face, tight centered crop and missing-face fallback passed")
