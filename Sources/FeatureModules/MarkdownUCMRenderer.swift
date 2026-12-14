// Architecture: MicrokernelModules
// Layer: Feature module / Domain
import Foundation
import UIKit

struct MarkdownUCMRenderer: FeatureUCMServiceAPI, Sendable {
    var serviceUCMIdentifier: String { "markdown" }

    func ucmAttributedString(markdownUCMValue: String) -> NSAttributedString {
        let resultUCMValue = NSMutableAttributedString()
        let linesUCMValue = markdownUCMValue.components(separatedBy: "\n")
        var inCodeBlockUCMValue = false
        for rawLineUCMValue in linesUCMValue {
            let lineUCMValue = rawLineUCMValue
            if lineUCMValue.trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                inCodeBlockUCMValue.toggle()
                continue
            }
            if inCodeBlockUCMValue {
                resultUCMValue.append(NSAttributedString(
                    string: lineUCMValue + "\n",
                    attributes: [
                        .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .regular),
                        .foregroundColor: UIColor.secondaryLabel
                    ]
                ))
                continue
            }
            var fontUCMValue = UIFont.systemFont(ofSize: 16)
            var textUCMValue = lineUCMValue
            if lineUCMValue.hasPrefix("# ") {
                textUCMValue = String(lineUCMValue.dropFirst(2))
                fontUCMValue = .systemFont(ofSize: 26, weight: .bold)
            } else if lineUCMValue.hasPrefix("## ") {
                textUCMValue = String(lineUCMValue.dropFirst(3))
                fontUCMValue = .systemFont(ofSize: 21, weight: .bold)
            } else if lineUCMValue.hasPrefix("### ") {
                textUCMValue = String(lineUCMValue.dropFirst(4))
                fontUCMValue = .systemFont(ofSize: 18, weight: .semibold)
            } else if lineUCMValue.hasPrefix("- ") || lineUCMValue.hasPrefix("* ") {
                textUCMValue = "• " + String(lineUCMValue.dropFirst(2))
            } else if lineUCMValue.hasPrefix("> ") {
                textUCMValue = String(lineUCMValue.dropFirst(2))
                fontUCMValue = .italicSystemFont(ofSize: 15)
            }
            let attributedLineUCMValue = NSMutableAttributedString(
                string: textUCMValue,
                attributes: [.font: fontUCMValue, .foregroundColor: UIColor.label]
            )
            let patternUCMValue = "\\*\\*(.+?)\\*\\*"
            if let regexUCMValue = try? NSRegularExpression(pattern: patternUCMValue) {
                let matchesUCMValue = regexUCMValue.matches(
                    in: textUCMValue,
                    range: NSRange(location: 0, length: (textUCMValue as NSString).length)
                )
                for matchUCMValue in matchesUCMValue.reversed() {
                    attributedLineUCMValue.addAttributes(
                        [.font: UIFont.systemFont(ofSize: fontUCMValue.pointSize, weight: .bold)],
                        range: matchUCMValue.range
                    )
                }
            }
            resultUCMValue.append(attributedLineUCMValue)
            resultUCMValue.append(NSAttributedString(string: "\n"))
        }
        let paragraphUCMValue = NSMutableParagraphStyle()
        paragraphUCMValue.lineSpacing = 5
        paragraphUCMValue.paragraphSpacing = 4
        resultUCMValue.addAttribute(
            .paragraphStyle,
            value: paragraphUCMValue,
            range: NSRange(location: 0, length: resultUCMValue.length)
        )
        return resultUCMValue
    }

    func ucmPDFData(titleUCMValue: String, markdownUCMValue: String) -> Data? {
        let pageRectUCMValue = CGRect(x: 0, y: 0, width: 595, height: 842)
        let marginUCMValue: CGFloat = 40
        let attributedUCMValue = ucmAttributedString(markdownUCMValue: markdownUCMValue)
        let rendererUCMValue = UIGraphicsPDFRenderer(bounds: pageRectUCMValue)
        return rendererUCMValue.pdfData { contextUCMValue in
            var currentYUCMValue = marginUCMValue
            contextUCMValue.beginPage()
            let titleAttributesUCMValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 20, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            (titleUCMValue as NSString).draw(
                at: CGPoint(x: marginUCMValue, y: currentYUCMValue),
                withAttributes: titleAttributesUCMValue
            )
            currentYUCMValue += 40
            attributedUCMValue.enumerateAttributes(
                in: NSRange(location: 0, length: attributedUCMValue.length)
            ) { _, rangeUCMValue, _ in
                let substringUCMValue = (attributedUCMValue.string as NSString).substring(with: rangeUCMValue)
                let attributesUCMValue = attributedUCMValue.attributes(at: rangeUCMValue.location, effectiveRange: nil)
                let fontUCMValue = (attributesUCMValue[.font] as? UIFont) ?? UIFont.systemFont(ofSize: 16)
                let lineHeightUCMValue = fontUCMValue.lineHeight + 2
                if currentYUCMValue + lineHeightUCMValue > pageRectUCMValue.height - marginUCMValue {
                    contextUCMValue.beginPage()
                    currentYUCMValue = marginUCMValue
                }
                (substringUCMValue as NSString).draw(
                    in: CGRect(
                        x: marginUCMValue,
                        y: currentYUCMValue,
                        width: pageRectUCMValue.width - marginUCMValue * 2,
                        height: lineHeightUCMValue + 2
                    ),
                    withAttributes: attributesUCMValue
                )
                currentYUCMValue += lineHeightUCMValue
            }
        }
    }

    func ucmHTML(titleUCMValue: String, markdownUCMValue: String) -> String {
        let escapedUCMValue = markdownUCMValue
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
        let bodyUCMValue = escapedUCMValue
            .components(separatedBy: "\n")
            .map { lineUCMValue -> String in
                if lineUCMValue.hasPrefix("### ") {
                    return "<h3>\(lineUCMValue.dropFirst(4))</h3>"
                } else if lineUCMValue.hasPrefix("## ") {
                    return "<h2>\(lineUCMValue.dropFirst(3))</h2>"
                } else if lineUCMValue.hasPrefix("# ") {
                    return "<h1>\(lineUCMValue.dropFirst(2))</h1>"
                } else if lineUCMValue.hasPrefix("- ") {
                    return "<li>\(lineUCMValue.dropFirst(2))</li>"
                } else if lineUCMValue.trimmingCharacters(in: .whitespaces).isEmpty {
                    return "<p></p>"
                }
                return "<p>\(lineUCMValue)</p>"
            }
            .joined(separator: "\n")
            .replacingOccurrences(of: "**", with: "")
        return """
        <!DOCTYPE html>
        <html lang="zh-CN"><head><meta charset="utf-8">
        <title>\(titleUCMValue)</title>
        <style>body{font-family:-apple-system,'PingFang SC';font-size:16px;line-height:1.7;margin:32px;color:#212121}h1,h2,h3{color:#111}</style>
        </head><body><h1>\(titleUCMValue)</h1>\(bodyUCMValue)</body></html>
        """
    }
}
