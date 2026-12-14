// Architecture: MicrokernelModules
// Layer: Feature module / Domain
import Foundation
import UIKit
import Vision

struct UCMOCRLine: Identifiable, Sendable {
    let id: UUID
    let textUCMValue: String
    let confidenceUCMValue: Float
    let boundingUCMValue: CGRect

    init(textUCMValue: String, confidenceUCMValue: Float, boundingUCMValue: CGRect) {
        self.id = UUID()
        self.textUCMValue = textUCMValue
        self.confidenceUCMValue = confidenceUCMValue
        self.boundingUCMValue = boundingUCMValue
    }
}

struct UCMOCRResult: Sendable {
    let linesUCMValue: [UCMOCRLine]

    var plainTextUCMValue: String {
        linesUCMValue.map(\.textUCMValue).joined(separator: "\n")
    }

    var lowConfidenceCountUCMValue: Int {
        linesUCMValue.filter { $0.confidenceUCMValue < 0.6 }.count
    }
}

struct OCRUCMFeature: FeatureUCMServiceAPI, Sendable {
    var serviceUCMIdentifier: String { "ocr" }

    func ucmSupportedLanguages() -> [String] {
        let requestUCMValue = VNRecognizeTextRequest()
        requestUCMValue.recognitionLevel = .accurate
        return (try? requestUCMValue.supportedRecognitionLanguages()) ?? ["zh-Hans", "en-US"]
    }

    func ucmRecognize(imageUCMValue: UIImage, languagesUCMValue: [String]) throws -> UCMOCRResult {
        guard let cgImageUCMValue = imageUCMValue.cgImage else { throw AppUCMError.invalidUCMRequest }
        let requestUCMValue = VNRecognizeTextRequest()
        requestUCMValue.recognitionLevel = .accurate
        requestUCMValue.usesLanguageCorrection = true
        let supportedUCMValue = Set(ucmSupportedLanguages())
        let requestedUCMValue = languagesUCMValue.filter(supportedUCMValue.contains)
        if !requestedUCMValue.isEmpty {
            requestUCMValue.recognitionLanguages = requestedUCMValue
        }
        let requestHandlerUCMValue = VNImageRequestHandler(cgImage: cgImageUCMValue, orientation: .up)
        try requestHandlerUCMValue.perform([requestUCMValue])
        let observationsUCMValue = requestUCMValue.results ?? []
        var linesUCMValue: [UCMOCRLine] = []
        for observationUCMValue in observationsUCMValue {
            guard let candidateUCMValue = observationUCMValue.topCandidates(1).first else { continue }
            let boxUCMValue = observationUCMValue.boundingBox
            let rectUCMValue = CGRect(
                x: boxUCMValue.minX,
                y: 1 - boxUCMValue.maxY,
                width: boxUCMValue.width,
                height: boxUCMValue.height
            )
            linesUCMValue.append(UCMOCRLine(
                textUCMValue: candidateUCMValue.string,
                confidenceUCMValue: candidateUCMValue.confidence,
                boundingUCMValue: rectUCMValue
            ))
        }
        return UCMOCRResult(linesUCMValue: linesUCMValue)
    }
}
