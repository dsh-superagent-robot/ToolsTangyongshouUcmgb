// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit

struct RedactionUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var modeUCMValue = 0
    @State private var keywordUCMValue = ""
    @State private var isWorkingUCMValue = false
    @State private var processedImagesUCMValue: [UIImage] = []
    @State private var detectedCountUCMValue = 0
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var isSavingUCMValue = false

    private var currentRecordUCMValue: RecordsUCMRecord? {
        guard let selectedRecordIDUCMValue else { return nil }
        return contextUCMValue.ucmRecord(selectedRecordIDUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "隐私打码", subtitleUCMValue: currentRecordUCMValue?.recordUCMTitle)
            if currentRecordUCMValue == nil {
                UCMRecordPicker(titleUCMValue: "选择文档") { recordUCMValue in
                    selectedRecordIDUCMValue = recordUCMValue.id
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if let firstUCMValue = processedImagesUCMValue.first ?? currentRecordUCMValue?.recordUCMPages.first.flatMap({ contextUCMValue.libraryUCMValue.ucmImage(for: $0) }) {
                            Image(uiImage: firstUCMValue)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 300)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .padding(.horizontal, 16)
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            Text("选择脱敏方式")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(UCMTheme.textPrimary)
                            ForEach(0..<3) { indexUCMValue in
                                Button {
                                    modeUCMValue = indexUCMValue
                                } label: {
                                    HStack(alignment: .top, spacing: 10) {
                                        Image(systemName: modeUCMValue == indexUCMValue ? "largecircle.fill.circle" : "circle")
                                            .foregroundStyle(modeUCMValue == indexUCMValue ? UCMTheme.brand : UCMTheme.textTertiary)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ucmModeTitle(indexUCMValue))
                                                .font(.system(size: 13, weight: .medium))
                                                .foregroundStyle(UCMTheme.textPrimary)
                                            Text(ucmModeDetail(indexUCMValue))
                                                .font(.system(size: 10))
                                                .foregroundStyle(UCMTheme.textTertiary)
                                        }
                                        Spacer()
                                    }
                                    .padding(10)
                                    .background(modeUCMValue == indexUCMValue ? UCMTheme.brand.opacity(0.06) : Color.clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(14)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                        .padding(.horizontal, 16)

                        if modeUCMValue == 1 {
                            TextField("输入要擦除的关键词", text: $keywordUCMValue)
                                .padding(12)
                                .background(UCMTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .padding(.horizontal, 16)
                        }

                        HStack(spacing: 12) {
                            Button {
                                runRedactionUCMValue()
                            } label: {
                                Text(isWorkingUCMValue ? "检测中…" : "开始检测")
                            }
                            .buttonStyle(UCMPrimaryButtonStyle(enabledUCMValue: !isWorkingUCMValue))
                            .disabled(isWorkingUCMValue)
                            Button {
                                saveCopyUCMValue()
                            } label: {
                                Text(isSavingUCMValue ? "保存中…" : "另存为脱敏副本")
                            }
                            .buttonStyle(UCMSecondaryButtonStyle())
                            .disabled(processedImagesUCMValue.isEmpty || isSavingUCMValue)
                        }
                        .padding(.horizontal, 16)

                        if detectedCountUCMValue > 0 {
                            Text("已检测并擦除 \(detectedCountUCMValue) 处敏感信息。")
                                .font(.system(size: 12))
                                .foregroundStyle(UCMTheme.brand)
                                .padding(.horizontal, 16)
                        }
                        Text("「自动检测」在本机用 OCR 与规则识别手机号、证件号、邮箱和银行卡号；「关键词擦除」按输入词匹配整行。原始文档不会被覆盖，结果另存为“已脱敏_原名”。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)
                }
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue { selectedRecordIDUCMValue = recordIdentifierUCMValue }
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private func ucmModeTitle(_ indexUCMValue: Int) -> String {
        switch indexUCMValue {
        case 0: "自动检测敏感信息"
        case 1: "关键词擦除"
        default: "全部文字擦除"
        }
    }

    private func ucmModeDetail(_ indexUCMValue: Int) -> String {
        switch indexUCMValue {
        case 0: "本机识别手机号、证件号、邮箱与银行卡号并打码"
        case 1: "输入词语，擦除所有匹配行"
        default: "对识别到的全部文字区域打码，适合彻底隐藏正文"
        }
    }

    private func runRedactionUCMValue() {
        guard let recordUCMValue = currentRecordUCMValue, !isWorkingUCMValue else { return }
        if modeUCMValue == 1 && keywordUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            messageUCMValue = "请先输入关键词"
            showsMessageUCMValue = true
            return
        }
        isWorkingUCMValue = true
        Task {
            defer { isWorkingUCMValue = false }
            var resultsUCMValue: [UIImage] = []
            var totalUCMValue = 0
            let pagesUCMValue = recordUCMValue.recordUCMPages.prefix(30)
            for pageUCMValue in pagesUCMValue {
                guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { continue }
                guard let ocrUCMValue = try? OCRUCMFeature().ucmRecognize(
                    imageUCMValue: imageUCMValue,
                    languagesUCMValue: ["zh-Hans", "en-US"]
                ) else {
                    resultsUCMValue.append(imageUCMValue)
                    continue
                }
                let matchedUCMValue = ocrUCMValue.linesUCMValue.filter { lineUCMValue in
                    switch modeUCMValue {
                    case 0:
                        return ucmIsSensitive(lineUCMValue.textUCMValue)
                    case 1:
                        return lineUCMValue.textUCMValue.contains(keywordUCMValue)
                    default:
                        return lineUCMValue.confidenceUCMValue >= 0.4
                    }
                }
                totalUCMValue += matchedUCMValue.count
                let rendererUCMValue = UIGraphicsImageRenderer(size: imageUCMValue.size)
                let redactedUCMValue = rendererUCMValue.image { contextUCMValue in
                    imageUCMValue.draw(in: CGRect(origin: .zero, size: imageUCMValue.size))
                    contextUCMValue.cgContext.setFillColor(UIColor.black.cgColor)
                    for lineUCMValue in matchedUCMValue {
                        let rectUCMValue = lineUCMValue.boundingUCMValue
                        contextUCMValue.cgContext.fill(CGRect(
                            x: rectUCMValue.minX * imageUCMValue.size.width - 2,
                            y: rectUCMValue.minY * imageUCMValue.size.height - 2,
                            width: rectUCMValue.width * imageUCMValue.size.width + 4,
                            height: rectUCMValue.height * imageUCMValue.size.height + 4
                        ))
                    }
                }
                resultsUCMValue.append(redactedUCMValue)
            }
            processedImagesUCMValue = resultsUCMValue
            detectedCountUCMValue = totalUCMValue
            if totalUCMValue == 0 {
                messageUCMValue = "未检测到匹配项，可更换关键词或改用“全部文字擦除”。"
                showsMessageUCMValue = true
            }
        }
    }

    private func ucmIsSensitive(_ textUCMValue: String) -> Bool {
        let patternsUCMValue = [
            "1[3-9]\\d{9}",
            "\\d{15}|\\d{17}[\\dXx]",
            "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}",
            "\\b\\d{16,19}\\b"
        ]
        for patternUCMValue in patternsUCMValue {
            if textUCMValue.range(of: patternUCMValue, options: .regularExpression) != nil {
                return true
            }
        }
        return false
    }

    private func saveCopyUCMValue() {
        guard let recordUCMValue = currentRecordUCMValue, !processedImagesUCMValue.isEmpty, !isSavingUCMValue else { return }
        isSavingUCMValue = true
        Task {
            defer { isSavingUCMValue = false }
            do {
                _ = try await contextUCMValue.libraryUCMValue.ucmSaveRecord(
                    titleUCMValue: "已脱敏_\(recordUCMValue.recordUCMTitle)",
                    kindUCMValue: recordUCMValue.recordUCMKind,
                    folderIDUCMValue: recordUCMValue.recordUCMFolderID,
                    imagesUCMValue: processedImagesUCMValue,
                    filterUCMValue: .original,
                    metadataUCMValue: ["redacted": "true"]
                )
                await contextUCMValue.ucmReload()
                messageUCMValue = "已保存脱敏副本，原始文档未被覆盖。"
                showsMessageUCMValue = true
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
                showsMessageUCMValue = true
            }
        }
    }
}

struct WatermarkUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var textUCMValue = "内部资料"
    @State private var opacityUCMValue: Double = 0.15
    @State private var fontSizeUCMValue: CGFloat = 44
    @State private var angleUCMValue: Double = 30
    @State private var tileUCMValue = false
    @State private var colorUCMValue: UIColor = .darkGray
    @State private var isSavingUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false

    private var currentRecordUCMValue: RecordsUCMRecord? {
        guard let selectedRecordIDUCMValue else { return nil }
        return contextUCMValue.ucmRecord(selectedRecordIDUCMValue)
    }

    private var previewImageUCMValue: UIImage? {
        guard let pageUCMValue = currentRecordUCMValue?.recordUCMPages.first,
              let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { return nil }
        return UCMImageProcessor.shared.ucmDrawingWatermark(
            on: imageUCMValue,
            textUCMValue: textUCMValue.isEmpty ? "内部资料" : textUCMValue,
            colorUCMValue: colorUCMValue,
            opacityUCMValue: opacityUCMValue,
            fontSizeUCMValue: fontSizeUCMValue,
            angleUCMValue: angleUCMValue,
            tileUCMValue: tileUCMValue
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "水印",
                trailingUCMValue: currentRecordUCMValue == nil ? nil : AnyView(
                    Button {
                        saveCopyUCMValue()
                    } label: {
                        Text(isSavingUCMValue ? "保存中…" : "应用")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(UCMTheme.brand)
                    }
                    .disabled(isSavingUCMValue)
                )
            )
            if currentRecordUCMValue == nil {
                UCMRecordPicker(titleUCMValue: "选择文档") { recordUCMValue in
                    selectedRecordIDUCMValue = recordUCMValue.id
                }
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        if let previewImageUCMValue {
                            Image(uiImage: previewImageUCMValue)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 300)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .padding(.horizontal, 16)
                        }
                        VStack(alignment: .leading, spacing: 14) {
                            TextField("请输入水印内容", text: $textUCMValue)
                                .padding(10)
                                .background(UCMTheme.listBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .onChange(of: textUCMValue) { valueUCMValue in
                                    if valueUCMValue.count > 50 { textUCMValue = String(valueUCMValue.prefix(50)) }
                                }
                            sliderRow(titleUCMValue: "透明度 \(Int(opacityUCMValue * 100))%", valueUCMValue: $opacityUCMValue, rangeUCMValue: 0.05...0.6)
                            sliderRow(titleUCMValue: "字号 \(Int(fontSizeUCMValue))", valueUCMValue: $fontSizeUCMValue, rangeUCMValue: 20...100)
                            sliderRow(titleUCMValue: "旋转 \(Int(angleUCMValue))°", valueUCMValue: $angleUCMValue, rangeUCMValue: 0...45)
                            Toggle("平铺水印", isOn: $tileUCMValue).tint(UCMTheme.brand)
                            HStack(spacing: 10) {
                                ForEach([UIColor.darkGray, UIColor.black, UIColor.systemRed, UIColor.systemBlue, UIColor.white], id: \.self) { optionUCMValue in
                                    Button {
                                        colorUCMValue = optionUCMValue
                                    } label: {
                                        Circle()
                                            .fill(Color(uiColor: optionUCMValue))
                                            .frame(width: 26, height: 26)
                                            .overlay(Circle().stroke(colorUCMValue == optionUCMValue ? UCMTheme.brand : Color.gray.opacity(0.3), lineWidth: 2))
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                        .padding(.horizontal, 16)
                        Text("应用后会生成“原名_水印”的新文档，原始文档保持不变。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                    }
                    .padding(.vertical, 12)
                }
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue { selectedRecordIDUCMValue = recordIdentifierUCMValue }
            textUCMValue = contextUCMValue.settingsUCMValue.watermarkTextUCMValue
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private func sliderRow(titleUCMValue: String, valueUCMValue: Binding<Double>, rangeUCMValue: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titleUCMValue)
                .font(.system(size: 11))
                .foregroundStyle(UCMTheme.textSecondary)
            Slider(value: valueUCMValue, in: rangeUCMValue).tint(UCMTheme.brand)
        }
    }

    private func sliderRow(titleUCMValue: String, valueUCMValue: Binding<CGFloat>, rangeUCMValue: ClosedRange<CGFloat>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titleUCMValue)
                .font(.system(size: 11))
                .foregroundStyle(UCMTheme.textSecondary)
            Slider(value: valueUCMValue, in: rangeUCMValue).tint(UCMTheme.brand)
        }
    }

    private func saveCopyUCMValue() {
        guard let recordUCMValue = currentRecordUCMValue, !isSavingUCMValue else { return }
        guard !textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            messageUCMValue = "请输入水印内容"
            showsMessageUCMValue = true
            return
        }
        isSavingUCMValue = true
        Task {
            defer { isSavingUCMValue = false }
            var imagesUCMValue: [UIImage] = []
            for pageUCMValue in recordUCMValue.recordUCMPages {
                guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { continue }
                imagesUCMValue.append(UCMImageProcessor.shared.ucmDrawingWatermark(
                    on: imageUCMValue,
                    textUCMValue: textUCMValue,
                    colorUCMValue: colorUCMValue,
                    opacityUCMValue: opacityUCMValue,
                    fontSizeUCMValue: fontSizeUCMValue,
                    angleUCMValue: angleUCMValue,
                    tileUCMValue: tileUCMValue
                ))
            }
            do {
                _ = try await contextUCMValue.libraryUCMValue.ucmSaveRecord(
                    titleUCMValue: "\(recordUCMValue.recordUCMTitle)_水印",
                    kindUCMValue: recordUCMValue.recordUCMKind,
                    folderIDUCMValue: recordUCMValue.recordUCMFolderID,
                    imagesUCMValue: imagesUCMValue,
                    filterUCMValue: .original
                )
                await contextUCMValue.ucmReload()
                messageUCMValue = "水印已应用到全部页面，并另存为新文档。"
                showsMessageUCMValue = true
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
                showsMessageUCMValue = true
            }
        }
    }
}
