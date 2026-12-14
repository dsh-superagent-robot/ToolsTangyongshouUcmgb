// Architecture: MicrokernelModules
// Layer: Application / Domain
import Foundation
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

enum UCMFilter: String, CaseIterable, Identifiable, Sendable {
    case original
    case lighten
    case enhance
    case blackWhite
    case eco
    case grayscale
    case invert
    case noShadow
    case noHandwriting
    case omnifix
    case noWatermark
    case antiGlare

    var id: String { rawValue }

    var ucmTitle: String {
        switch self {
        case .original: "原图"
        case .lighten: "增亮"
        case .enhance: "增强"
        case .blackWhite: "黑白"
        case .eco: "省墨"
        case .grayscale: "灰度"
        case .invert: "反色"
        case .noShadow: "去阴影"
        case .noHandwriting: "去手写"
        case .omnifix: "云端增强"
        case .noWatermark: "去水印"
        case .antiGlare: "抗反光"
        }
    }

    var ucmSystemIcon: String {
        switch self {
        case .original: "photo"
        case .lighten: "sun.max"
        case .enhance: "wand.and.stars"
        case .blackWhite: "circle.lefthalf.filled"
        case .eco: "leaf"
        case .grayscale: "circle.righthalf.filled"
        case .invert: "circle.dotted"
        case .noShadow: "shadow"
        case .noHandwriting: "eraser"
        case .omnifix: "sparkles"
        case .noWatermark: "drop.triangle"
        case .antiGlare: "sun.min"
        }
    }
}

struct UCMImageProcessor: Sendable {
    static let shared = UCMImageProcessor()

    private let contextUCMValue = CIContext(options: [.useSoftwareRenderer: false])

    func ucmFilteredImage(_ imageUCMValue: UIImage, filterUCMValue: UCMFilter) -> UIImage {
        guard filterUCMValue != .original, let inputUCMValue = CIImage(image: imageUCMValue) else {
            return imageUCMValue
        }
        let extentUCMValue = inputUCMValue.extent
        var outputUCMValue = inputUCMValue
        switch filterUCMValue {
        case .original:
            break
        case .lighten:
            let filterUCMValue = CIFilter.colorControls()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.brightness = 0.18
            filterUCMValue.contrast = 1.08
            filterUCMValue.saturation = 0.9
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .enhance:
            let filterUCMValue = CIFilter.colorControls()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.contrast = 1.32
            filterUCMValue.brightness = 0.06
            filterUCMValue.saturation = 0.75
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
            let sharpenUCMValue = CIFilter.sharpenLuminance()
            sharpenUCMValue.inputImage = outputUCMValue
            sharpenUCMValue.sharpness = 0.45
            outputUCMValue = sharpenUCMValue.outputImage ?? outputUCMValue
        case .blackWhite:
            let filterUCMValue = CIFilter.photoEffectNoir()
            filterUCMValue.inputImage = inputUCMValue
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .eco:
            let filterUCMValue = CIFilter.colorControls()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.saturation = 0.55
            filterUCMValue.contrast = 1.25
            filterUCMValue.brightness = 0.1
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .grayscale:
            let filterUCMValue = CIFilter.photoEffectMono()
            filterUCMValue.inputImage = inputUCMValue
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .invert:
            let filterUCMValue = CIFilter.colorInvert()
            filterUCMValue.inputImage = inputUCMValue
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .noShadow:
            let filterUCMValue = CIFilter.highlightShadowAdjust()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.shadowAmount = 1
            filterUCMValue.highlightAmount = 0.9
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
            let exposureUCMValue = CIFilter.exposureAdjust()
            exposureUCMValue.inputImage = outputUCMValue
            exposureUCMValue.ev = 0.4
            outputUCMValue = exposureUCMValue.outputImage ?? outputUCMValue
        case .noHandwriting:
            let filterUCMValue = CIFilter.colorControls()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.saturation = 0
            filterUCMValue.contrast = 1.9
            filterUCMValue.brightness = 0.12
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .omnifix:
            let filterUCMValue = CIFilter.colorControls()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.contrast = 1.4
            filterUCMValue.brightness = 0.1
            filterUCMValue.saturation = 0.4
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
            let sharpenUCMValue = CIFilter.sharpenLuminance()
            sharpenUCMValue.inputImage = outputUCMValue
            sharpenUCMValue.sharpness = 0.8
            outputUCMValue = sharpenUCMValue.outputImage ?? outputUCMValue
        case .noWatermark:
            let filterUCMValue = CIFilter.colorControls()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.brightness = 0.24
            filterUCMValue.contrast = 1.12
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        case .antiGlare:
            let filterUCMValue = CIFilter.highlightShadowAdjust()
            filterUCMValue.inputImage = inputUCMValue
            filterUCMValue.highlightAmount = 0.4
            filterUCMValue.shadowAmount = 0.8
            outputUCMValue = filterUCMValue.outputImage ?? inputUCMValue
        }
        guard let cgImageUCMValue = contextUCMValue.createCGImage(outputUCMValue, from: extentUCMValue) else {
            return imageUCMValue
        }
        return UIImage(cgImage: cgImageUCMValue, scale: imageUCMValue.scale, orientation: imageUCMValue.imageOrientation)
    }

    func ucmRotatedImage(_ imageUCMValue: UIImage, degreesUCMValue: Int) -> UIImage {
        let normalizedUCMValue = ((degreesUCMValue % 360) + 360) % 360
        guard normalizedUCMValue != 0 else { return imageUCMValue }
        let radiansUCMValue = CGFloat(normalizedUCMValue) * .pi / 180
        let widthUCMValue = imageUCMValue.size.width
        let heightUCMValue = imageUCMValue.size.height
        let rotatedBoundsUCMValue = CGRect(origin: .zero, size: CGSize(width: widthUCMValue, height: heightUCMValue))
            .applying(CGAffineTransform(rotationAngle: radiansUCMValue))
        let rendererUCMValue = UIGraphicsImageRenderer(size: rotatedBoundsUCMValue.size)
        return rendererUCMValue.image { rendererContextUCMValue in
            let contextUCMValue = rendererContextUCMValue.cgContext
            contextUCMValue.translateBy(x: rotatedBoundsUCMValue.width / 2, y: rotatedBoundsUCMValue.height / 2)
            contextUCMValue.rotate(by: radiansUCMValue)
            imageUCMValue.draw(in: CGRect(
                x: -widthUCMValue / 2,
                y: -heightUCMValue / 2,
                width: widthUCMValue,
                height: heightUCMValue
            ))
        }
    }

    func ucmThumbnail(_ imageUCMValue: UIImage, maxLengthUCMValue: CGFloat = 480) -> UIImage {
        let widthUCMValue = imageUCMValue.size.width
        let heightUCMValue = imageUCMValue.size.height
        guard widthUCMValue > 0, heightUCMValue > 0 else { return imageUCMValue }
        let scaleUCMValue = min(1, maxLengthUCMValue / max(widthUCMValue, heightUCMValue))
        let targetUCMValue = CGSize(width: widthUCMValue * scaleUCMValue, height: heightUCMValue * scaleUCMValue)
        let rendererUCMValue = UIGraphicsImageRenderer(size: targetUCMValue)
        return rendererUCMValue.image { _ in
            imageUCMValue.draw(in: CGRect(origin: .zero, size: targetUCMValue))
        }
    }

    func ucmDetectDocumentQuad(_ imageUCMValue: UIImage) -> [CGPoint]? {
        guard let cgImageUCMValue = imageUCMValue.cgImage else { return nil }
        let requestUCMValue = VNDetectRectanglesRequest()
        requestUCMValue.maximumObservations = 1
        requestUCMValue.minimumConfidence = 0.6
        requestUCMValue.minimumAspectRatio = 0.2
        requestUCMValue.maximumAspectRatio = 1
        let handlerUCMValue = VNImageRequestHandler(cgImage: cgImageUCMValue, orientation: .up)
        guard (try? handlerUCMValue.perform([requestUCMValue])) != nil,
              let observationUCMValue = requestUCMValue.results?.first else { return nil }
        let widthUCMValue = CGFloat(cgImageUCMValue.width)
        let heightUCMValue = CGFloat(cgImageUCMValue.height)
        func pointUCMValue(_ normalizedUCMValue: CGPoint) -> CGPoint {
            CGPoint(x: normalizedUCMValue.x * widthUCMValue, y: (1 - normalizedUCMValue.y) * heightUCMValue)
        }
        return [
            pointUCMValue(observationUCMValue.topLeft),
            pointUCMValue(observationUCMValue.topRight),
            pointUCMValue(observationUCMValue.bottomRight),
            pointUCMValue(observationUCMValue.bottomLeft)
        ]
    }

    func ucmPerspectiveCorrected(_ imageUCMValue: UIImage, quadUCMValue: [CGPoint]) -> UIImage {
        guard quadUCMValue.count == 4, let inputUCMValue = CIImage(image: imageUCMValue) else {
            return imageUCMValue
        }
        let topLeftUCMValue = quadUCMValue[0]
        let topRightUCMValue = quadUCMValue[1]
        let bottomRightUCMValue = quadUCMValue[2]
        let bottomLeftUCMValue = quadUCMValue[3]
        let widthTopUCMValue = hypot(topRightUCMValue.x - topLeftUCMValue.x, topRightUCMValue.y - topLeftUCMValue.y)
        let widthBottomUCMValue = hypot(bottomRightUCMValue.x - bottomLeftUCMValue.x, bottomRightUCMValue.y - bottomLeftUCMValue.y)
        let heightLeftUCMValue = hypot(bottomLeftUCMValue.x - topLeftUCMValue.x, bottomLeftUCMValue.y - topLeftUCMValue.y)
        let heightRightUCMValue = hypot(bottomRightUCMValue.x - topRightUCMValue.x, bottomRightUCMValue.y - topRightUCMValue.y)
        let widthUCMValue = max(widthTopUCMValue, widthBottomUCMValue)
        let heightUCMValue = max(heightLeftUCMValue, heightRightUCMValue)
        guard widthUCMValue > 40, heightUCMValue > 40 else { return imageUCMValue }
        let filterUCMValue = CIFilter.perspectiveCorrection()
        filterUCMValue.inputImage = inputUCMValue
        filterUCMValue.topLeft = topLeftUCMValue
        filterUCMValue.topRight = topRightUCMValue
        filterUCMValue.bottomLeft = bottomLeftUCMValue
        filterUCMValue.bottomRight = bottomRightUCMValue
        guard let outputUCMValue = filterUCMValue.outputImage,
              let cgImageUCMValue = contextUCMValue.createCGImage(outputUCMValue, from: outputUCMValue.extent) else {
            return imageUCMValue
        }
        return UIImage(cgImage: cgImageUCMValue, scale: imageUCMValue.scale, orientation: .up)
    }

    func ucmApplyingMosaic(
        to imageUCMValue: UIImage,
        strokesUCMValue: [UIBezierPath],
        lineWidthUCMValue: CGFloat,
        textRectsUCMValue: [CGRect] = []
    ) -> UIImage {
        guard let cgImageUCMValue = imageUCMValue.cgImage else { return imageUCMValue }
        let widthUCMValue = CGFloat(cgImageUCMValue.width)
        let heightUCMValue = CGFloat(cgImageUCMValue.height)
        let rendererUCMValue = UIGraphicsImageRenderer(size: CGSize(width: widthUCMValue, height: heightUCMValue))
        return rendererUCMValue.image { rendererContextUCMValue in
            imageUCMValue.draw(in: CGRect(x: 0, y: 0, width: widthUCMValue, height: heightUCMValue))
            let contextUCMValue = rendererContextUCMValue.cgContext
            contextUCMValue.setFillColor(UIColor.black.cgColor)
            for rectUCMValue in textRectsUCMValue {
                let scaledUCMValue = CGRect(
                    x: rectUCMValue.minX * widthUCMValue,
                    y: rectUCMValue.minY * heightUCMValue,
                    width: rectUCMValue.width * widthUCMValue,
                    height: rectUCMValue.height * heightUCMValue
                )
                contextUCMValue.fill(scaledUCMValue)
            }
            contextUCMValue.setBlendMode(.normal)
            contextUCMValue.setStrokeColor(UIColor.black.cgColor)
            contextUCMValue.setLineWidth(lineWidthUCMValue)
            contextUCMValue.setLineCap(.round)
            for pathUCMValue in strokesUCMValue {
                let transformUCMValue = CGAffineTransform(scaleX: widthUCMValue, y: heightUCMValue)
                let copiedUCMValue = pathUCMValue.copy() as? UIBezierPath
                copiedUCMValue?.apply(transformUCMValue)
                copiedUCMValue?.stroke()
            }
        }
    }

    func ucmDrawingWatermark(
        on imageUCMValue: UIImage,
        textUCMValue: String,
        colorUCMValue: UIColor,
        opacityUCMValue: Double,
        fontSizeUCMValue: CGFloat,
        angleUCMValue: Double,
        tileUCMValue: Bool
    ) -> UIImage {
        let rendererUCMValue = UIGraphicsImageRenderer(size: imageUCMValue.size)
        return rendererUCMValue.image { rendererContextUCMValue in
            imageUCMValue.draw(in: CGRect(origin: .zero, size: imageUCMValue.size))
            let contextUCMValue = rendererContextUCMValue.cgContext
            contextUCMValue.saveGState()
            let paragraphUCMValue = NSMutableParagraphStyle()
            paragraphUCMValue.alignment = .center
            let attributesUCMValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: fontSizeUCMValue, weight: .semibold),
                .foregroundColor: colorUCMValue.withAlphaComponent(opacityUCMValue),
                .paragraphStyle: paragraphUCMValue
            ]
            let rotationUCMValue = CGFloat(angleUCMValue) * .pi / 180
            if tileUCMValue {
                let stepXUCMValue = fontSizeUCMValue * CGFloat(textUCMValue.count) * 0.62 + 60
                let stepYUCMValue = fontSizeUCMValue * 3
                var yUCMValue = -imageUCMValue.size.height
                while yUCMValue < imageUCMValue.size.height * 2 {
                    var xUCMValue = -imageUCMValue.size.width
                    while xUCMValue < imageUCMValue.size.width * 2 {
                        contextUCMValue.saveGState()
                        contextUCMValue.translateBy(x: xUCMValue, y: yUCMValue)
                        contextUCMValue.rotate(by: rotationUCMValue)
                        (textUCMValue as NSString).draw(
                            at: CGPoint(x: 0, y: 0),
                            withAttributes: attributesUCMValue
                        )
                        contextUCMValue.restoreGState()
                        xUCMValue += stepXUCMValue
                    }
                    yUCMValue += stepYUCMValue
                }
            } else {
                contextUCMValue.translateBy(x: imageUCMValue.size.width / 2, y: imageUCMValue.size.height / 2)
                contextUCMValue.rotate(by: rotationUCMValue)
                let textSizeUCMValue = (textUCMValue as NSString).size(withAttributes: attributesUCMValue)
                (textUCMValue as NSString).draw(
                    at: CGPoint(x: -textSizeUCMValue.width / 2, y: -textSizeUCMValue.height / 2),
                    withAttributes: attributesUCMValue
                )
            }
            contextUCMValue.restoreGState()
        }
    }

    func ucmCollage(imagesUCMValue: [UIImage], rowsUCMValue: Int, columnsUCMValue: Int) -> UIImage {
        let rowsUCMValue = max(1, rowsUCMValue)
        let columnsUCMValue = max(1, columnsUCMValue)
        let cellSizeUCMValue = CGSize(width: 1200, height: 1600)
        let canvasUCMValue = CGSize(
            width: cellSizeUCMValue.width * CGFloat(columnsUCMValue),
            height: cellSizeUCMValue.height * CGFloat(rowsUCMValue)
        )
        let rendererUCMValue = UIGraphicsImageRenderer(size: canvasUCMValue)
        return rendererUCMValue.image { rendererContextUCMValue in
            UIColor.white.setFill()
            rendererContextUCMValue.fill(CGRect(origin: .zero, size: canvasUCMValue))
            for indexUCMValue in 0..<(rowsUCMValue * columnsUCMValue) {
                guard indexUCMValue < imagesUCMValue.count else { break }
                let rowUCMValue = indexUCMValue / columnsUCMValue
                let columnUCMValue = indexUCMValue % columnsUCMValue
                let frameUCMValue = CGRect(
                    x: CGFloat(columnUCMValue) * cellSizeUCMValue.width + 12,
                    y: CGFloat(rowUCMValue) * cellSizeUCMValue.height + 12,
                    width: cellSizeUCMValue.width - 24,
                    height: cellSizeUCMValue.height - 24
                )
                let imageUCMValue = imagesUCMValue[indexUCMValue]
                let imageAspectUCMValue = imageUCMValue.size.width / max(imageUCMValue.size.height, 1)
                let frameAspectUCMValue = frameUCMValue.width / max(frameUCMValue.height, 1)
                var drawRectUCMValue = frameUCMValue
                if imageAspectUCMValue > frameAspectUCMValue {
                    drawRectUCMValue.size.height = frameUCMValue.width / imageAspectUCMValue
                    drawRectUCMValue.origin.y += (frameUCMValue.height - drawRectUCMValue.height) / 2
                } else {
                    drawRectUCMValue.size.width = frameUCMValue.height * imageAspectUCMValue
                    drawRectUCMValue.origin.x += (frameUCMValue.width - drawRectUCMValue.width) / 2
                }
                imageUCMValue.draw(in: drawRectUCMValue)
            }
        }
    }

    func ucmLongImage(imagesUCMValue: [UIImage], maxPixelHeightUCMValue: CGFloat = 18_000) -> (imageUCMValue: UIImage, truncatedUCMValue: Bool) {
        guard !imagesUCMValue.isEmpty else {
            return (UIImage(), false)
        }
        let targetWidthUCMValue: CGFloat = 1240
        var scaledUCMValue: [UIImage] = []
        var totalHeightUCMValue: CGFloat = 0
        var truncatedUCMValue = false
        for imageUCMValue in imagesUCMValue {
            let ratioUCMValue = targetWidthUCMValue / max(imageUCMValue.size.width, 1)
            let heightUCMValue = imageUCMValue.size.height * ratioUCMValue
            if totalHeightUCMValue + heightUCMValue > maxPixelHeightUCMValue {
                truncatedUCMValue = true
                break
            }
            let sizeUCMValue = CGSize(width: targetWidthUCMValue, height: heightUCMValue)
            let rendererUCMValue = UIGraphicsImageRenderer(size: sizeUCMValue)
            let scaledImageUCMValue = rendererUCMValue.image { _ in
                imageUCMValue.draw(in: CGRect(origin: .zero, size: sizeUCMValue))
            }
            scaledUCMValue.append(scaledImageUCMValue)
            totalHeightUCMValue += heightUCMValue
        }
        guard !scaledUCMValue.isEmpty else { return (UIImage(), true) }
        let canvasUCMValue = CGSize(width: targetWidthUCMValue, height: totalHeightUCMValue)
        let rendererUCMValue = UIGraphicsImageRenderer(size: canvasUCMValue)
        let combinedUCMValue = rendererUCMValue.image { _ in
            var offsetYUCMValue: CGFloat = 0
            for imageUCMValue in scaledUCMValue {
                imageUCMValue.draw(at: CGPoint(x: 0, y: offsetYUCMValue))
                offsetYUCMValue += imageUCMValue.size.height
            }
        }
        return (combinedUCMValue, truncatedUCMValue)
    }

    func ucmPDFData(
        imagesUCMValue: [UIImage],
        pageSizeUCMValue: CGSize = CGSize(width: 595, height: 842),
        watermarkUCMValue: (text: String, opacity: CGFloat)? = nil,
        pageNumbersUCMValue: Bool = false
    ) -> Data? {
        guard !imagesUCMValue.isEmpty else { return nil }
        let dataUCMValue = NSMutableData()
        guard let consumerUCMValue = CGDataConsumer(data: dataUCMValue as CFMutableData) else { return nil }
        var mediaBoxUCMValue = CGRect(origin: .zero, size: pageSizeUCMValue)
        guard let contextUCMValue = CGContext(consumer: consumerUCMValue, mediaBox: &mediaBoxUCMValue, nil) else {
            return nil
        }
        for (indexUCMValue, imageUCMValue) in imagesUCMValue.enumerated() {
            contextUCMValue.beginPDFPage(nil)
            contextUCMValue.saveGState()
            let imageSizeUCMValue = imageUCMValue.size
            let scaleUCMValue = min(
                pageSizeUCMValue.width / max(imageSizeUCMValue.width, 1),
                pageSizeUCMValue.height / max(imageSizeUCMValue.height, 1)
            )
            let drawSizeUCMValue = CGSize(
                width: imageSizeUCMValue.width * scaleUCMValue,
                height: imageSizeUCMValue.height * scaleUCMValue
            )
            let drawRectUCMValue = CGRect(
                x: (pageSizeUCMValue.width - drawSizeUCMValue.width) / 2,
                y: (pageSizeUCMValue.height - drawSizeUCMValue.height) / 2,
                width: drawSizeUCMValue.width,
                height: drawSizeUCMValue.height
            )
            if let cgImageUCMValue = imageUCMValue.cgImage {
                contextUCMValue.draw(cgImageUCMValue, in: drawRectUCMValue)
            }
            contextUCMValue.restoreGState()
            if let watermarkUCMValue, !watermarkUCMValue.text.isEmpty {
                contextUCMValue.saveGState()
                let fontSizeUCMValue: CGFloat = 28
                let attributesUCMValue: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: fontSizeUCMValue, weight: .semibold),
                    .foregroundColor: UIColor.black.withAlphaComponent(watermarkUCMValue.opacity)
                ]
                let textUCMValue = watermarkUCMValue.text as NSString
                let textSizeUCMValue = textUCMValue.size(withAttributes: attributesUCMValue)
                contextUCMValue.translateBy(x: pageSizeUCMValue.width / 2, y: pageSizeUCMValue.height / 2)
                contextUCMValue.rotate(by: -.pi / 6)
                textUCMValue.draw(
                    at: CGPoint(x: -textSizeUCMValue.width / 2, y: -textSizeUCMValue.height / 2),
                    withAttributes: attributesUCMValue
                )
                contextUCMValue.restoreGState()
            }
            if pageNumbersUCMValue {
                let attributesUCMValue: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 10),
                    .foregroundColor: UIColor.darkGray
                ]
                let textUCMValue = "\(indexUCMValue + 1) / \(imagesUCMValue.count)" as NSString
                let sizeUCMValue = textUCMValue.size(withAttributes: attributesUCMValue)
                textUCMValue.draw(
                    at: CGPoint(x: (pageSizeUCMValue.width - sizeUCMValue.width) / 2, y: 18),
                    withAttributes: attributesUCMValue
                )
            }
            contextUCMValue.endPDFPage()
        }
        contextUCMValue.closePDF()
        return dataUCMValue as Data
    }

}
