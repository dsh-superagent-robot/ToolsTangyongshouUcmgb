// Architecture: MicrokernelModules
// Layer: Feature module / Domain
import Foundation
import UIKit
import Vision
import CoreImage

struct UCMIDPhotoSpec: Identifiable, Sendable {
    let idUCMValue: String
    let nameUCMValue: String
    let widthMMUCMValue: Int
    let heightMMUCMValue: Int
    let pixelWidthUCMValue: Int
    let pixelHeightUCMValue: Int

    var id: String { idUCMValue }

    static let ucmAll: [UCMIDPhotoSpec] = [
        .init(idUCMValue: "one-inch", nameUCMValue: "一寸", widthMMUCMValue: 25, heightMMUCMValue: 35, pixelWidthUCMValue: 295, pixelHeightUCMValue: 413),
        .init(idUCMValue: "small-two-inch", nameUCMValue: "小二寸", widthMMUCMValue: 35, heightMMUCMValue: 45, pixelWidthUCMValue: 413, pixelHeightUCMValue: 531),
        .init(idUCMValue: "two-inch", nameUCMValue: "二寸", widthMMUCMValue: 35, heightMMUCMValue: 49, pixelWidthUCMValue: 413, pixelHeightUCMValue: 579),
        .init(idUCMValue: "large-one-inch", nameUCMValue: "大一寸", widthMMUCMValue: 33, heightMMUCMValue: 48, pixelWidthUCMValue: 390, pixelHeightUCMValue: 567),
        .init(idUCMValue: "passport", nameUCMValue: "护照", widthMMUCMValue: 33, heightMMUCMValue: 48, pixelWidthUCMValue: 390, pixelHeightUCMValue: 567),
        .init(idUCMValue: "visa", nameUCMValue: "签证", widthMMUCMValue: 50, heightMMUCMValue: 50, pixelWidthUCMValue: 600, pixelHeightUCMValue: 600)
    ]
}

enum UCMIDPhotoBackground: String, CaseIterable, Identifiable, Sendable {
    case blue
    case red
    case white
    case gray
    case yellow

    var id: String { rawValue }

    var ucmTitle: String {
        switch self {
        case .blue: "蓝色"
        case .red: "红色"
        case .white: "白色"
        case .gray: "灰色"
        case .yellow: "黄色"
        }
    }

    var ucmColor: UIColor {
        switch self {
        case .blue: UIColor(red: 0.26, green: 0.55, blue: 0.94, alpha: 1)
        case .red: UIColor(red: 0.86, green: 0.16, blue: 0.18, alpha: 1)
        case .white: .white
        case .gray: UIColor(white: 0.85, alpha: 1)
        case .yellow: UIColor(red: 0.96, green: 0.83, blue: 0.37, alpha: 1)
        }
    }
}

struct IDPhotoUCMFeature: FeatureUCMServiceAPI, Sendable {
    var serviceUCMIdentifier: String { "idPhoto" }

    func ucmComposite(foregroundUCMValue: UIImage, backgroundUCMValue: UIColor) -> UIImage? {
        guard let cgImageUCMValue = foregroundUCMValue.cgImage else { return nil }
        let requestUCMValue = VNGeneratePersonSegmentationRequest()
        requestUCMValue.qualityLevel = .accurate
        requestUCMValue.outputPixelFormat = kCVPixelFormatType_OneComponent8
        let handlerUCMValue = VNImageRequestHandler(cgImage: cgImageUCMValue, orientation: .up)
        guard (try? handlerUCMValue.perform([requestUCMValue])) != nil,
              let observationUCMValue = requestUCMValue.results?.first else { return nil }
        let maskUCMValue = CIImage(cvPixelBuffer: observationUCMValue.pixelBuffer)
        let inputUCMValue = CIImage(cgImage: cgImageUCMValue)
        let scaleXUCMValue = inputUCMValue.extent.width / maskUCMValue.extent.width
        let scaleYUCMValue = inputUCMValue.extent.height / maskUCMValue.extent.height
        let scaledMaskUCMValue = maskUCMValue.transformed(by: CGAffineTransform(scaleX: scaleXUCMValue, y: scaleYUCMValue))
        let backgroundCIImageUCMValue = CIImage(color: CIColor(color: backgroundUCMValue))
            .cropped(to: inputUCMValue.extent)
        guard let blendFilterUCMValue = CIFilter(name: "CIBlendWithMask") else { return nil }
        blendFilterUCMValue.setValue(inputUCMValue, forKey: kCIInputImageKey)
        blendFilterUCMValue.setValue(backgroundCIImageUCMValue, forKey: kCIInputBackgroundImageKey)
        blendFilterUCMValue.setValue(scaledMaskUCMValue, forKey: kCIInputMaskImageKey)
        guard let outputUCMValue = blendFilterUCMValue.outputImage,
              let outputCGUCMValue = CIContext().createCGImage(outputUCMValue, from: inputUCMValue.extent) else {
            return nil
        }
        return UIImage(cgImage: outputCGUCMValue, scale: foregroundUCMValue.scale, orientation: .up)
    }

    func ucmCroppedToSpec(_ imageUCMValue: UIImage, specUCMValue: UCMIDPhotoSpec) -> UIImage {
        let targetAspectUCMValue = CGFloat(specUCMValue.widthMMUCMValue) / CGFloat(max(specUCMValue.heightMMUCMValue, 1))
        let imageAspectUCMValue = imageUCMValue.size.width / max(imageUCMValue.size.height, 1)
        var cropRectUCMValue = CGRect(origin: .zero, size: imageUCMValue.size)
        if imageAspectUCMValue > targetAspectUCMValue {
            let widthUCMValue = imageUCMValue.size.height * targetAspectUCMValue
            cropRectUCMValue.origin.x = (imageUCMValue.size.width - widthUCMValue) / 2
            cropRectUCMValue.size.width = widthUCMValue
        } else {
            let heightUCMValue = imageUCMValue.size.width / targetAspectUCMValue
            cropRectUCMValue.origin.y = max(0, (imageUCMValue.size.height - heightUCMValue) * 0.35)
            cropRectUCMValue.size.height = heightUCMValue
        }
        let targetSizeUCMValue = CGSize(
            width: CGFloat(specUCMValue.pixelWidthUCMValue),
            height: CGFloat(specUCMValue.pixelHeightUCMValue)
        )
        return UIGraphicsImageRenderer(size: targetSizeUCMValue).image { _ in
            imageUCMValue.draw(in: CGRect(origin: .zero, size: targetSizeUCMValue))
        }
    }
}
