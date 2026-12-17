// Cut a person out of a photo for an EEZ cover.
// Uses Apple's Vision "lift subject" model (macOS 14+), so nothing is downloaded.
//
//   swift cutout.swift <input image> <output.png> [--color] [--all]
//
// Output: transparent PNG cropped to the person, black and white by default
// (pass --color to keep colour). By default only the largest subject is kept;
// pass --all to keep every subject Vision finds (e.g. two people side by side).
import Foundation
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins

let args = CommandLine.arguments
guard args.count >= 3 else {
    FileHandle.standardError.write("usage: swift cutout.swift <input> <output.png> [--color] [--all]\n".data(using: .utf8)!)
    exit(2)
}
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[2])
let keepColor = args.contains("--color")
let keepAll = args.contains("--all")

guard let source = CIImage(contentsOf: input, options: [.applyOrientationProperty: true]) else {
    FileHandle.standardError.write("cannot read \(input.path)\n".data(using: .utf8)!); exit(1)
}
let handler = VNImageRequestHandler(ciImage: source)
let request = VNGenerateForegroundInstanceMaskRequest()
do { try handler.perform([request]) } catch {
    FileHandle.standardError.write("vision failed: \(error)\n".data(using: .utf8)!); exit(1)
}
guard let result = request.results?.first, !result.allInstances.isEmpty else {
    FileHandle.standardError.write("no person or subject found in the photo\n".data(using: .utf8)!); exit(3)
}

// Pick the instances to keep: all, or the one with the most mask pixels.
var instances = result.allInstances
if !keepAll && instances.count > 1 {
    var best = instances.first!, bestArea = -1
    for i in instances {
        guard let m = try? result.generateScaledMaskForImage(forInstances: IndexSet(integer: i), from: handler) else { continue }
        let ci = CIImage(cvPixelBuffer: m)
        let avg = CIFilter.areaAverage(); avg.inputImage = ci; avg.extent = ci.extent
        var px = [Float](repeating: 0, count: 4)
        CIContext().render(avg.outputImage!, toBitmap: &px, rowBytes: 16, bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBAf, colorSpace: nil)
        let area = Int(px[0] * 1_000_000)
        if area > bestArea { bestArea = area; best = i }
    }
    instances = IndexSet(integer: best)
}

guard let masked = try? result.generateMaskedImage(ofInstances: instances, from: handler, croppedToInstancesExtent: true) else {
    FileHandle.standardError.write("could not build the cut-out\n".data(using: .utf8)!); exit(1)
}
var image = CIImage(cvPixelBuffer: masked)
if !keepColor {
    let mono = CIFilter.colorControls()
    mono.inputImage = image; mono.saturation = 0; mono.contrast = 1.08; mono.brightness = 0
    image = mono.outputImage!
}
let ctx = CIContext()
do {
    try ctx.writePNGRepresentation(of: image, to: output, format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
} catch {
    FileHandle.standardError.write("cannot write \(output.path): \(error)\n".data(using: .utf8)!); exit(1)
}
print("\(output.path) \(Int(image.extent.width))x\(Int(image.extent.height))")
