import Foundation
import CoreImage
import CoreGraphics
import ImageIO

let fixtureURL=URL(fileURLWithPath:CommandLine.arguments[1])
guard let original=qawalibDecodeImage(try Data(contentsOf:fixtureURL)) else { fatalError("fixture missing") }
let context=CIContext(options:[.cacheIntermediates:false])
let proof=URL(fileURLWithPath:"build/auto-fit-proof",isDirectory:true)
try FileManager.default.createDirectory(at:proof,withIntermediateDirectories:true)

func pixels(_ image:CIImage)->CGImage { context.createCGImage(image,from:image.extent)! }
func check(_ image:CGImage,aspect:CGFloat,name:String,expectFace:Bool=true) throws -> QawalibPreparedFace {
  let result=try qawalibPrepareFace(image,aspect:aspect,character:true)
  precondition(result.image.width==800)
  precondition(abs(CGFloat(result.image.width)/CGFloat(result.image.height)-aspect)<0.005)
  if expectFace {
    precondition(result.detected,"No face detected: \(name)")
    precondition(result.landmarksAligned,"No eye landmarks: \(name)")
    guard let eyes=result.eyeCenter,let mouth=result.mouthCenter else { fatalError(name) }
    precondition(abs(eyes.x/CGFloat(result.image.width)-0.5)<0.01,name)
    precondition(abs(eyes.y/CGFloat(result.image.height)-0.62)<0.01,name)
    precondition(mouth.y>0 && mouth.y<eyes.y,"Mouth must remain below eyes and inside opening: \(name)")
  }else {
    precondition(!result.detected && result.warning != nil)
  }
  try qawalibEncode(result.image,type:"public.png")!.write(to:proof.appendingPathComponent(name+".png"))
  print("Automatic alignment passed: \(name), aspect \(aspect), landmarks \(result.landmarksAligned)")
  return result
}

let catalogData=try Data(contentsOf:URL(fileURLWithPath:"assets/templates/catalog.json"))
let catalog=try JSONSerialization.jsonObject(with:catalogData) as! [String:Any]
let templates=catalog["templates"] as! [[String:Any]]
for template in templates {
  let pages=template["pages"] as! [[String:Any]]
  for page in pages {
    let layers=page["layers"] as! [[String:Any]]
    for layer in layers where (layer["type"] as? String)=="face" {
      let width=layer["w"] as! Double, height=layer["h"] as! Double
      _=try check(original,aspect:CGFloat(width/height),name:(template["id"] as! String))
    }
  }
}
let base=CIImage(cgImage:original)
for (name,angle) in [("tilt-left",-0.25),("tilt-right",0.25)] {
  let turned=base.transformed(by:CGAffineTransform(rotationAngle:CGFloat(angle)))
  _=try check(pixels(turned),aspect:1,name:name)
}
for (name,orientation) in [("sideways",CGImagePropertyOrientation.right),("upside-down",.down)] {
  _=try check(pixels(base.oriented(orientation)),aspect:1,name:name)
}
let dim=base.applyingFilter("CIExposureAdjust",parameters:[kCIInputEVKey:-0.5])
_=try check(pixels(dim),aspect:1,name:"dim-light")

// Two copies at different sizes: the right-hand face must win.
let canvas=CGRect(x:0,y:0,width:1800,height:1000)
let backdrop=CIImage(color:CIColor.white).cropped(to:canvas)
let large=base.transformed(by:CGAffineTransform(scaleX:0.6,y:0.6))
  .transformed(by:CGAffineTransform(translationX:900,y:100))
let small=base.transformed(by:CGAffineTransform(scaleX:0.25,y:0.25))
  .transformed(by:CGAffineTransform(translationX:100,y:300))
let group=pixels(large.composited(over:small.composited(over:backdrop)).cropped(to:canvas))
let groupResult=try check(group,aspect:1,name:"multiple-faces")
precondition(groupResult.selectedFaceBounds!.midX>0.5,"The larger right-hand face must be selected")
precondition(groupResult.warning != nil,"Multiple-face selection must be disclosed")
let blank=pixels(CIImage(color:CIColor(red:0.2,green:0.5,blue:0.7)).cropped(to:CGRect(x:0,y:0,width:900,height:500)))
_=try check(blank,aspect:0.8,name:"no-face",expectFace:false)

// Raw pixels are rotated left, with EXIF requiring a right rotation.
let raw=pixels(base.oriented(.left))
let encoded=NSMutableData()
let destination=CGImageDestinationCreateWithData(encoded as CFMutableData,"public.jpeg" as CFString,1,nil)!
CGImageDestinationAddImage(destination,raw,[kCGImagePropertyOrientation:6] as CFDictionary)
precondition(CGImageDestinationFinalize(destination))
let decoded=qawalibDecodeImage(encoded as Data)!
precondition(decoded.width==original.width && decoded.height==original.height,"EXIF dimensions")
_=try check(decoded,aspect:1,name:"exif-right")
print("Native automatic fit: all openings, tilt, sideways, EXIF, lighting, multiple and absent faces passed")
