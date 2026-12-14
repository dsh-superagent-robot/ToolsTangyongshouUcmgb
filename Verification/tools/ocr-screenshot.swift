import Foundation
import Vision
import AppKit

guard CommandLine.arguments.count > 1 else {
    FileHandle.standardError.write(Data("usage: ocr-screenshot <image>\n".utf8))
    exit(2)
}
let pathUCM = CommandLine.arguments[1]
guard let imageUCM = NSImage(contentsOfFile: pathUCM) else {
    FileHandle.standardError.write(Data("cannot open image\n".utf8))
    exit(1)
}
var rectUCM = CGRect(origin: .zero, size: imageUCM.size)
guard let cgUCM = imageUCM.cgImage(forProposedRect: &rectUCM, context: nil, hints: nil) else {
    FileHandle.standardError.write(Data("cannot decode image\n".utf8))
    exit(1)
}
let requestUCM = VNRecognizeTextRequest()
requestUCM.recognitionLevel = .accurate
requestUCM.recognitionLanguages = ["zh-Hans", "en-US"]
requestUCM.usesLanguageCorrection = true
let handlerUCM = VNImageRequestHandler(cgImage: cgUCM, orientation: .up)
try handlerUCM.perform([requestUCM])
let resultsUCM = requestUCM.results ?? []
print("TEXT_COUNT: \(resultsUCM.count)")
for observationUCM in resultsUCM {
    if let textUCM = observationUCM.topCandidates(1).first?.string {
        print(textUCM)
    }
}
