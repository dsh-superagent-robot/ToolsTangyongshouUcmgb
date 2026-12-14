// Architecture: MicrokernelModules
// Layer: Feature module / Domain
import Foundation
import UIKit
import PDFKit
import CoreGraphics

struct PDFUCMFeature: FeatureUCMServiceAPI, Sendable {
    var serviceUCMIdentifier: String { "pdf" }

    func ucmDocument(from dataUCMValue: Data, passwordUCMValue: String? = nil) -> PDFDocument? {
        guard let documentUCMValue = PDFDocument(data: dataUCMValue) else { return nil }
        if documentUCMValue.isLocked {
            guard let passwordUCMValue, documentUCMValue.unlock(withPassword: passwordUCMValue) else { return nil }
        }
        return documentUCMValue
    }

    func ucmPageCount(_ dataUCMValue: Data) -> Int {
        ucmDocument(from: dataUCMValue)?.pageCount ?? 0
    }

    func ucmPageImages(from dataUCMValue: Data, maxPagesUCMValue: Int = 500, passwordUCMValue: String? = nil) -> [UIImage] {
        guard let documentUCMValue = ucmDocument(from: dataUCMValue, passwordUCMValue: passwordUCMValue) else { return [] }
        let countUCMValue = min(documentUCMValue.pageCount, maxPagesUCMValue)
        var imagesUCMValue: [UIImage] = []
        for indexUCMValue in 0..<countUCMValue {
            guard let pageUCMValue = documentUCMValue.page(at: indexUCMValue) else { continue }
            let boundsUCMValue = pageUCMValue.bounds(for: .mediaBox)
            let targetWidthUCMValue: CGFloat = 1400
            let scaleUCMValue = targetWidthUCMValue / max(boundsUCMValue.width, 1)
            let targetSizeUCMValue = CGSize(
                width: targetWidthUCMValue,
                height: boundsUCMValue.height * scaleUCMValue
            )
            let rendererUCMValue = UIGraphicsImageRenderer(size: targetSizeUCMValue)
            let pageImageUCMValue = rendererUCMValue.image { rendererContextUCMValue in
                UIColor.white.setFill()
                rendererContextUCMValue.fill(CGRect(origin: .zero, size: targetSizeUCMValue))
                let contextUCMValue = rendererContextUCMValue.cgContext
                contextUCMValue.saveGState()
                contextUCMValue.translateBy(x: 0, y: targetSizeUCMValue.height)
                contextUCMValue.scaleBy(x: scaleUCMValue, y: -scaleUCMValue)
                pageUCMValue.draw(with: .mediaBox, to: contextUCMValue)
                contextUCMValue.restoreGState()
            }
            imagesUCMValue.append(pageImageUCMValue)
        }
        return imagesUCMValue
    }

    func ucmText(from dataUCMValue: Data) -> String {
        guard let documentUCMValue = ucmDocument(from: dataUCMValue) else { return "" }
        var textUCMValue = ""
        for indexUCMValue in 0..<min(documentUCMValue.pageCount, 500) {
            if let pageTextUCMValue = documentUCMValue.page(at: indexUCMValue)?.string, !pageTextUCMValue.isEmpty {
                textUCMValue += pageTextUCMValue + "\n"
            }
        }
        return textUCMValue
    }

    func ucmMerge(_ documentsUCMValue: [Data]) -> Data? {
        let outputUCMValue = PDFDocument()
        var pageCountUCMValue = 0
        for dataUCMValue in documentsUCMValue {
            guard let documentUCMValue = ucmDocument(from: dataUCMValue) else { continue }
            for indexUCMValue in 0..<documentUCMValue.pageCount {
                guard pageCountUCMValue < 500,
                      let pageUCMValue = documentUCMValue.page(at: indexUCMValue)?.copy() as? PDFPage else { continue }
                outputUCMValue.insert(pageUCMValue, at: outputUCMValue.pageCount)
                pageCountUCMValue += 1
            }
        }
        return outputUCMValue.pageCount > 0 ? outputUCMValue.dataRepresentation() : nil
    }

    func ucmExtracting(_ dataUCMValue: Data, pageIndexesUCMValue: [Int]) -> Data? {
        guard let documentUCMValue = ucmDocument(from: dataUCMValue) else { return nil }
        let outputUCMValue = PDFDocument()
        for indexUCMValue in pageIndexesUCMValue where indexUCMValue >= 0 && indexUCMValue < documentUCMValue.pageCount {
            if let pageUCMValue = documentUCMValue.page(at: indexUCMValue)?.copy() as? PDFPage {
                outputUCMValue.insert(pageUCMValue, at: outputUCMValue.pageCount)
            }
        }
        return outputUCMValue.pageCount > 0 ? outputUCMValue.dataRepresentation() : nil
    }

    func ucmRotated(_ dataUCMValue: Data, pageIndexUCMValue: Int, degreesUCMValue: Int) -> Data? {
        guard let documentUCMValue = ucmDocument(from: dataUCMValue),
              let pageUCMValue = documentUCMValue.page(at: pageIndexUCMValue) else { return nil }
        pageUCMValue.rotation = (pageUCMValue.rotation + degreesUCMValue) % 360
        return documentUCMValue.dataRepresentation()
    }

    /// 以降低分辨率的方式重新生成 PDF，达到压缩体积的目的。
    func ucmCompressed(_ dataUCMValue: Data, maxWidthUCMValue: CGFloat) -> Data? {
        guard let documentUCMValue = ucmDocument(from: dataUCMValue) else { return nil }
        let imagesUCMValue = ucmPageImages(from: dataUCMValue, maxPagesUCMValue: min(documentUCMValue.pageCount, 500))
        guard !imagesUCMValue.isEmpty else { return nil }
        let scaledImagesUCMValue = imagesUCMValue.map { imageUCMValue -> UIImage in
            let scaleUCMValue = min(1, maxWidthUCMValue / max(imageUCMValue.size.width, 1))
            guard scaleUCMValue < 0.99 else { return imageUCMValue }
            let targetSizeUCMValue = CGSize(
                width: imageUCMValue.size.width * scaleUCMValue,
                height: imageUCMValue.size.height * scaleUCMValue
            )
            return UIGraphicsImageRenderer(size: targetSizeUCMValue).image { _ in
                imageUCMValue.draw(in: CGRect(origin: .zero, size: targetSizeUCMValue))
            }
        }
        return UCMImageProcessor.shared.ucmPDFData(
            imagesUCMValue: scaledImagesUCMValue,
            pageSizeUCMValue: CGSize(width: 595, height: 842)
        )
    }

    func ucmEncryptedPDF(imagesUCMValue: [UIImage], passwordUCMValue: String) -> Data? {
        guard passwordUCMValue.count >= 6, passwordUCMValue.count <= 64 else { return nil }
        let dataUCMValue = NSMutableData()
        guard let consumerUCMValue = CGDataConsumer(data: dataUCMValue as CFMutableData) else { return nil }
        var mediaBoxUCMValue = CGRect(x: 0, y: 0, width: 595, height: 842)
        let auxiliaryUCMValue: [CFString: Any] = [
            kCGPDFContextUserPassword: passwordUCMValue,
            kCGPDFContextOwnerPassword: passwordUCMValue,
            kCGPDFContextEncryptionKeyLength: 256,
            kCGPDFContextAllowsPrinting: true,
            kCGPDFContextAllowsCopying: true
        ]
        guard let contextUCMValue = CGContext(
            consumer: consumerUCMValue,
            mediaBox: &mediaBoxUCMValue,
            auxiliaryUCMValue as CFDictionary
        ) else { return nil }
        for imageUCMValue in imagesUCMValue {
            contextUCMValue.beginPDFPage(nil)
            let boundsUCMValue = mediaBoxUCMValue
            let scaleUCMValue = min(
                boundsUCMValue.width / max(imageUCMValue.size.width, 1),
                boundsUCMValue.height / max(imageUCMValue.size.height, 1)
            )
            let drawSizeUCMValue = CGSize(
                width: imageUCMValue.size.width * scaleUCMValue,
                height: imageUCMValue.size.height * scaleUCMValue
            )
            let drawRectUCMValue = CGRect(
                x: (boundsUCMValue.width - drawSizeUCMValue.width) / 2,
                y: (boundsUCMValue.height - drawSizeUCMValue.height) / 2,
                width: drawSizeUCMValue.width,
                height: drawSizeUCMValue.height
            )
            if let cgImageUCMValue = imageUCMValue.cgImage {
                contextUCMValue.draw(cgImageUCMValue, in: drawRectUCMValue)
            }
            contextUCMValue.endPDFPage()
        }
        contextUCMValue.closePDF()
        return dataUCMValue as Data
    }
}
