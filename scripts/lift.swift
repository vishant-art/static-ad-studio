// Cut the main subject out of a photo with Apple's Vision framework (macOS 14+).
// Free, runs on the device, and keeps the real pixels: nothing is redrawn.
//
// Usage:
//   swift lift.swift <input image> <output.png>             # all subjects found
//   swift lift.swift <input image> <output.png> 1,2         # only these instances
//
// The output keeps the full frame of the source photo (transparent around the
// subject). That lets cutout_check.py tell whether the product was cut off by
// the edge of the photo. Trim it in the layout, not here.
//
// It prints how many separate subjects (instances) it found. Run once without
// the third argument, look at the result, then pick instances if needed.
import Vision
import CoreImage
import AppKit

let args = CommandLine.arguments
if args.count < 3 || args.contains("--help") || args.contains("-h") {
    print("Usage: swift lift.swift <input image> <output.png> [instance list, e.g. 1,2]")
    exit(args.contains("--help") || args.contains("-h") ? 0 : 1)
}
guard let input = CIImage(contentsOf: URL(fileURLWithPath: args[1])) else {
    print("Could not read \(args[1])"); exit(1)
}
let handler = VNImageRequestHandler(ciImage: input)
let request = VNGenerateForegroundInstanceMaskRequest()
do { try handler.perform([request]) } catch { print("Vision failed: \(error)"); exit(1) }
guard let result = request.results?.first else { print("No subject found"); exit(1) }
print("instances found: \(result.allInstances.count)")
var chosen = result.allInstances
if args.count > 3 {
    let picked = args[3].split(separator: ",").compactMap { Int($0) }
    chosen = IndexSet(picked)
}
do {
    let buffer = try result.generateMaskedImage(ofInstances: chosen, from: handler, croppedToInstancesExtent: false)
    let out = CIImage(cvPixelBuffer: buffer)
    try CIContext().writePNGRepresentation(of: out, to: URL(fileURLWithPath: args[2]),
                                           format: .RGBA8, colorSpace: CGColorSpaceCreateDeviceRGB())
    print("saved \(args[2])")
} catch { print("Could not write cutout: \(error)"); exit(1) }
