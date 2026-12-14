// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit
import PencilKit

struct PKCanvasRepresentable: UIViewRepresentable {
    @Binding var drawingUCMValue: PKDrawing
    var toolColorUCMValue: UIColor = .black
    var lineWidthUCMValue: CGFloat = 3

    func makeUIView(context: Context) -> PKCanvasView {
        let canvasUCMValue = PKCanvasView()
        canvasUCMValue.backgroundColor = .clear
        canvasUCMValue.isOpaque = false
        canvasUCMValue.drawingPolicy = .anyInput
        canvasUCMValue.tool = PKInkingTool(.pen, color: toolColorUCMValue, width: lineWidthUCMValue)
        canvasUCMValue.delegate = context.coordinator
        return canvasUCMValue
    }

    func updateUIView(_ canvasUCMValue: PKCanvasView, context: Context) {
        if canvasUCMValue.drawing != drawingUCMValue {
            canvasUCMValue.drawing = drawingUCMValue
        }
        canvasUCMValue.tool = PKInkingTool(.pen, color: toolColorUCMValue, width: lineWidthUCMValue)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(drawingUCMValue: $drawingUCMValue)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        @Binding var drawingUCMValue: PKDrawing

        init(drawingUCMValue: Binding<PKDrawing>) {
            _drawingUCMValue = drawingUCMValue
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            drawingUCMValue = canvasView.drawing
        }
    }
}

struct AnnotationUCMScreen: View {
    @Environment(\.dismiss) private var dismissUCMValue
    let imageUCMValue: UIImage
    let onApplyUCMValue: (UIImage) -> Void
    @State private var drawingUCMValue = PKDrawing()
    @State private var inkColorUCMValue: UIColor = .black
    @State private var lineWidthUCMValue: CGFloat = 3

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "手写批注",
                trailingUCMValue: AnyView(
                    Button("应用") {
                        applyUCMValue()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.brand)
                )
            )
            ScrollView {
                ZStack {
                    Image(uiImage: imageUCMValue)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 520)
                    PKCanvasRepresentable(
                        drawingUCMValue: $drawingUCMValue,
                        toolColorUCMValue: inkColorUCMValue,
                        lineWidthUCMValue: lineWidthUCMValue
                    )
                    .frame(maxHeight: 520)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
            }
            HStack(spacing: 12) {
                ForEach([UIColor.black, UIColor.red, UIColor.systemBlue], id: \.self) { colorUCMValue in
                    Button {
                        inkColorUCMValue = colorUCMValue
                    } label: {
                        Circle()
                            .fill(Color(uiColor: colorUCMValue))
                            .frame(width: 26, height: 26)
                            .overlay(Circle().stroke(inkColorUCMValue == colorUCMValue ? UCMTheme.brand : Color.clear, lineWidth: 2))
                    }
                }
                Slider(value: $lineWidthUCMValue, in: 1...10)
                    .frame(width: 100)
                    .tint(UCMTheme.brand)
                Spacer()
                Button("清除") {
                    drawingUCMValue = PKDrawing()
                }
                .font(.system(size: 13))
                .foregroundStyle(.red)
            }
            .padding(16)
            Text("在页面上直接绘制批注，应用后会写入当前页。")
                .font(.system(size: 10))
                .foregroundStyle(UCMTheme.textTertiary)
                .padding(.bottom, 12)
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .presentationDetents([.large])
    }

    private func applyUCMValue() {
        guard !drawingUCMValue.strokes.isEmpty else {
            dismissUCMValue()
            return
        }
        let displaySizeUCMValue = CGSize(width: 1000, height: 1000)
        let drawingImageUCMValue = drawingUCMValue.image(from: CGRect(origin: .zero, size: displaySizeUCMValue), scale: 1)
        let rendererUCMValue = UIGraphicsImageRenderer(size: imageUCMValue.size)
        let mergedUCMValue = rendererUCMValue.image { _ in
            imageUCMValue.draw(in: CGRect(origin: .zero, size: imageUCMValue.size))
            drawingImageUCMValue.draw(in: CGRect(origin: .zero, size: imageUCMValue.size))
        }
        onApplyUCMValue(mergedUCMValue)
        dismissUCMValue()
    }
}

struct MosaicUCMScreen: View {
    @Environment(\.dismiss) private var dismissUCMValue
    let imageUCMValue: UIImage
    let onApplyUCMValue: (UIImage) -> Void
    @State private var boxesUCMValue: [CGRect] = []
    @State private var dragStartUCMValue: CGPoint?
    @State private var dragCurrentUCMValue: CGPoint?
    @State private var autoDetectedUCMValue = false
    @State private var isDetectingUCMValue = false
    @State private var messageUCMValue: String?

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "马赛克打码",
                trailingUCMValue: AnyView(
                    Button("应用") {
                        applyUCMValue()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.brand)
                )
            )
            ScrollView {
                VStack(spacing: 12) {
                    GeometryReader { proxyUCMValue in
                        ZStack(alignment: .topLeading) {
                            Image(uiImage: imageUCMValue)
                                .resizable()
                                .scaledToFit()
                                .frame(width: proxyUCMValue.size.width, height: proxyUCMValue.size.height)
                            ForEach(Array(boxesUCMValue.enumerated()), id: \.offset) { _, boxUCMValue in
                                Rectangle()
                                    .fill(Color.black)
                                    .frame(width: boxUCMValue.width, height: boxUCMValue.height)
                                    .offset(x: boxUCMValue.minX, y: boxUCMValue.minY)
                            }
                            if let dragStartUCMValue, let dragCurrentUCMValue {
                                Rectangle()
                                    .fill(Color.black.opacity(0.75))
                                    .frame(
                                        width: abs(dragCurrentUCMValue.x - dragStartUCMValue.x),
                                        height: abs(dragCurrentUCMValue.y - dragStartUCMValue.y)
                                    )
                                    .offset(
                                        x: min(dragStartUCMValue.x, dragCurrentUCMValue.x),
                                        y: min(dragStartUCMValue.y, dragCurrentUCMValue.y)
                                    )
                            }
                        }
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 4)
                                .onChanged { valueUCMValue in
                                    if dragStartUCMValue == nil { dragStartUCMValue = valueUCMValue.startLocation }
                                    dragCurrentUCMValue = valueUCMValue.location
                                }
                                .onEnded { valueUCMValue in
                                    defer {
                                        dragStartUCMValue = nil
                                        dragCurrentUCMValue = nil
                                    }
                                    guard let startUCMValue = dragStartUCMValue else { return }
                                    let endUCMValue = valueUCMValue.location
                                    let rectUCMValue = CGRect(
                                        x: min(startUCMValue.x, endUCMValue.x),
                                        y: min(startUCMValue.y, endUCMValue.y),
                                        width: abs(endUCMValue.x - startUCMValue.x),
                                        height: abs(endUCMValue.y - startUCMValue.y)
                                    )
                                    if rectUCMValue.width > 8, rectUCMValue.height > 8 {
                                        boxesUCMValue.append(rectUCMValue)
                                    }
                                }
                        )
                    }
                    .frame(height: 460)
                    .padding(.horizontal, 16)

                    HStack(spacing: 12) {
                        Button {
                            boxesUCMValue.removeAll()
                        } label: {
                            Label("清除", systemImage: "trash")
                                .font(.system(size: 12))
                        }
                        .foregroundStyle(.red)
                        Button {
                            autoDetectTextUCMValue()
                        } label: {
                            Label(isDetectingUCMValue ? "识别中…" : "自动识别文字", systemImage: "text.viewfinder")
                                .font(.system(size: 12))
                        }
                        .foregroundStyle(UCMTheme.brand)
                        .disabled(isDetectingUCMValue)
                        Spacer()
                    }
                    .padding(.horizontal, 16)

                    Text("单指拖拽选择要擦除的区域；自动识别会用 OCR 定位文字并打码。")
                        .font(.system(size: 10))
                        .foregroundStyle(UCMTheme.textTertiary)
                        .padding(.horizontal, 16)
                    if let messageUCMValue {
                        Text(messageUCMValue)
                            .font(.system(size: 11))
                            .foregroundStyle(.red)
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .presentationDetents([.large])
    }

    private func autoDetectTextUCMValue() {
        isDetectingUCMValue = true
        messageUCMValue = nil
        Task {
            defer { isDetectingUCMValue = false }
            do {
                let resultUCMValue = try OCRUCMFeature().ucmRecognize(imageUCMValue: imageUCMValue, languagesUCMValue: ["zh-Hans", "en-US"])
                let imageAspectUCMValue = imageUCMValue.size.width / max(imageUCMValue.size.height, 1)
                let displayWidthUCMValue: CGFloat = 375 - 32
                let displayHeightUCMValue = min(460, displayWidthUCMValue / imageAspectUCMValue)
                let actualWidthUCMValue = min(displayWidthUCMValue, displayHeightUCMValue * imageAspectUCMValue)
                let offsetXUCMValue = (displayWidthUCMValue - actualWidthUCMValue) / 2
                let offsetYUCMValue = (displayHeightUCMValue - displayHeightUCMValue) / 2
                boxesUCMValue = resultUCMValue.linesUCMValue.map { lineUCMValue in
                    let normalizedUCMValue = lineUCMValue.boundingUCMValue
                    return CGRect(
                        x: offsetXUCMValue + normalizedUCMValue.minX * actualWidthUCMValue,
                        y: offsetYUCMValue + normalizedUCMValue.minY * displayHeightUCMValue,
                        width: normalizedUCMValue.width * actualWidthUCMValue,
                        height: normalizedUCMValue.height * displayHeightUCMValue
                    )
                }
                autoDetectedUCMValue = true
                if boxesUCMValue.isEmpty {
                    messageUCMValue = "未检测到文字，可手动框选需要遮挡的区域。"
                }
            } catch {
                messageUCMValue = "文字识别失败，请手动框选。"
            }
        }
    }

    private func applyUCMValue() {
        guard !boxesUCMValue.isEmpty else {
            dismissUCMValue()
            return
        }
        let displayWidthUCMValue: CGFloat = 375 - 32
        let displayHeightUCMValue: CGFloat = 460
        let imageAspectUCMValue = imageUCMValue.size.width / max(imageUCMValue.size.height, 1)
        let actualWidthUCMValue = min(displayWidthUCMValue, displayHeightUCMValue * imageAspectUCMValue)
        let actualHeightUCMValue = min(displayHeightUCMValue, actualWidthUCMValue / imageAspectUCMValue)
        let offsetXUCMValue = (displayWidthUCMValue - actualWidthUCMValue) / 2
        let offsetYUCMValue = (displayHeightUCMValue - actualHeightUCMValue) / 2
        let normalizedBoxesUCMValue = boxesUCMValue.map { boxUCMValue in
            CGRect(
                x: (boxUCMValue.minX - offsetXUCMValue) / actualWidthUCMValue,
                y: (boxUCMValue.minY - offsetYUCMValue) / actualHeightUCMValue,
                width: boxUCMValue.width / actualWidthUCMValue,
                height: boxUCMValue.height / actualHeightUCMValue
            )
        }
        let rendererUCMValue = UIGraphicsImageRenderer(size: imageUCMValue.size)
        let mergedUCMValue = rendererUCMValue.image { rendererContextUCMValue in
            imageUCMValue.draw(in: CGRect(origin: .zero, size: imageUCMValue.size))
            rendererContextUCMValue.cgContext.setFillColor(UIColor.black.cgColor)
            for boxUCMValue in normalizedBoxesUCMValue {
                rendererContextUCMValue.cgContext.fill(CGRect(
                    x: boxUCMValue.minX * imageUCMValue.size.width,
                    y: boxUCMValue.minY * imageUCMValue.size.height,
                    width: boxUCMValue.width * imageUCMValue.size.width,
                    height: boxUCMValue.height * imageUCMValue.size.height
                ))
            }
        }
        onApplyUCMValue(mergedUCMValue)
        dismissUCMValue()
    }
}

struct WatermarkEditorSheet: View {
    @Environment(\.dismiss) private var dismissUCMValue
    let onApplyUCMValue: (UCMWatermarkSettings) -> Void
    @State private var textUCMValue: String
    @State private var opacityUCMValue: Double = 0.15
    @State private var fontSizeUCMValue: CGFloat = 44
    @State private var angleUCMValue: Double = 30
    @State private var tileUCMValue = false
    @State private var colorUCMValue: UIColor = .darkGray

    init(defaultTextUCMValue: String, onApplyUCMValue: @escaping (UCMWatermarkSettings) -> Void) {
        self.onApplyUCMValue = onApplyUCMValue
        _textUCMValue = State(initialValue: defaultTextUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "添加文字水印",
                trailingUCMValue: AnyView(
                    Button("应用") {
                        guard !textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                        onApplyUCMValue(UCMWatermarkSettings(
                            textUCMValue: textUCMValue,
                            opacityUCMValue: opacityUCMValue,
                            fontSizeUCMValue: fontSizeUCMValue,
                            angleUCMValue: angleUCMValue,
                            tileUCMValue: tileUCMValue,
                            colorUCMValue: colorUCMValue
                        ))
                        dismissUCMValue()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.brand)
                )
            )
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TextField("请输入水印内容", text: $textUCMValue)
                        .padding(12)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .onChange(of: textUCMValue) { valueUCMValue in
                            if valueUCMValue.count > 50 {
                                textUCMValue = String(valueUCMValue.prefix(50))
                            }
                        }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("透明度 \(Int(opacityUCMValue * 100))%")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textSecondary)
                        Slider(value: $opacityUCMValue, in: 0.05...0.6)
                            .tint(UCMTheme.brand)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("字号")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textSecondary)
                        Slider(value: $fontSizeUCMValue, in: 20...100)
                            .tint(UCMTheme.brand)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("旋转 \(Int(angleUCMValue))°")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textSecondary)
                        Slider(value: $angleUCMValue, in: 0...45)
                            .tint(UCMTheme.brand)
                    }
                    Toggle("平铺水印", isOn: $tileUCMValue)
                        .tint(UCMTheme.brand)
                        .font(.system(size: 13))
                    HStack(spacing: 10) {
                        ForEach([UIColor.darkGray, UIColor.black, UIColor.systemRed, UIColor.systemBlue, UIColor.white], id: \.self) { colorUCMValue in
                            Button {
                                self.colorUCMValue = colorUCMValue
                            } label: {
                                Circle()
                                    .fill(Color(uiColor: colorUCMValue))
                                    .frame(width: 28, height: 28)
                                    .overlay(Circle().stroke(self.colorUCMValue == colorUCMValue ? UCMTheme.brand : Color.gray.opacity(0.3), lineWidth: 2))
                            }
                        }
                    }
                    Text("水印将应用到当前文档全部页面。")
                        .font(.system(size: 10))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
                .padding(16)
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .presentationDetents([.medium, .large])
    }
}

struct SignaturePadSheet: View {
    @Environment(\.dismiss) private var dismissUCMValue
    let onApplyUCMValue: (UIImage) -> Void
    @State private var drawingUCMValue = PKDrawing()

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "手写签名",
                trailingUCMValue: AnyView(
                    Button("应用") {
                        applyUCMValue()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.brand)
                )
            )
            VStack(spacing: 12) {
                ZStack {
                    Color.white
                    PKCanvasRepresentable(drawingUCMValue: $drawingUCMValue, lineWidthUCMValue: 3)
                }
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(.horizontal, 16)
                Text("请在框内签名，签名仅保存在本机。")
                    .font(.system(size: 10))
                    .foregroundStyle(UCMTheme.textTertiary)
                Button("清除") {
                    drawingUCMValue = PKDrawing()
                }
                .font(.system(size: 13))
                .foregroundStyle(.red)
            }
            .padding(.top, 20)
            Spacer()
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .presentationDetents([.medium])
    }

    private func applyUCMValue() {
        guard !drawingUCMValue.strokes.isEmpty else {
            dismissUCMValue()
            return
        }
        let boundsUCMValue = drawingUCMValue.bounds.insetBy(dx: -8, dy: -8)
        let imageUCMValue = drawingUCMValue.image(from: boundsUCMValue, scale: 2)
        onApplyUCMValue(imageUCMValue)
        dismissUCMValue()
    }
}
