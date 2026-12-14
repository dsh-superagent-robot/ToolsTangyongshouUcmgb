// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit
import PhotosUI

struct SignatureUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @Environment(\.dismiss) private var dismissUCMValue
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var selectedPageUCMValue = 0
    @State private var imagesUCMValue: [UIImage] = []
    @State private var showsSignatureUCMValue = false
    @State private var isSavingUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false

    private var currentRecordUCMValue: RecordsUCMRecord? {
        guard let selectedRecordIDUCMValue else { return nil }
        return contextUCMValue.ucmRecord(selectedRecordIDUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "签名",
                subtitleUCMValue: currentRecordUCMValue?.recordUCMTitle,
                trailingUCMValue: currentRecordUCMValue == nil ? nil : AnyView(
                    Button {
                        saveUCMValue()
                    } label: {
                        Text(isSavingUCMValue ? "保存中…" : "保存")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(UCMTheme.brand)
                    }
                    .disabled(isSavingUCMValue || imagesUCMValue.isEmpty)
                )
            )
            if currentRecordUCMValue == nil {
                UCMRecordPicker(titleUCMValue: "选择文档") { recordUCMValue in
                    selectedRecordIDUCMValue = recordUCMValue.id
                    imagesUCMValue = recordUCMValue.recordUCMPages.compactMap { contextUCMValue.libraryUCMValue.ucmImage(for: $0) }
                    selectedPageUCMValue = 0
                }
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        if imagesUCMValue.indices.contains(selectedPageUCMValue) {
                            Image(uiImage: imagesUCMValue[selectedPageUCMValue])
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 340)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .padding(.horizontal, 16)
                        }
                        if imagesUCMValue.count > 1 {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(Array(imagesUCMValue.enumerated()), id: \.offset) { indexUCMValue, imageUCMValue in
                                        Button {
                                            selectedPageUCMValue = indexUCMValue
                                        } label: {
                                            Image(uiImage: imageUCMValue)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 46, height: 60)
                                                .clipped()
                                                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                        .stroke(selectedPageUCMValue == indexUCMValue ? UCMTheme.brand : Color.clear, lineWidth: 2)
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                        Button {
                            showsSignatureUCMValue = true
                        } label: {
                            Label("手写签名", systemImage: "signature")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(UCMTheme.brand)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .padding(.horizontal, 16)
                        Text("签名仅保存在本机，不保证法律效力或可验证性；如需有效电子签，请使用合规的电子签名服务。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)
                }
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue {
                selectedRecordIDUCMValue = recordIdentifierUCMValue
                imagesUCMValue = contextUCMValue.ucmRecord(recordIdentifierUCMValue)?.recordUCMPages.compactMap {
                    contextUCMValue.libraryUCMValue.ucmImage(for: $0)
                } ?? []
            }
        }
        .sheet(isPresented: $showsSignatureUCMValue) {
            SignaturePadSheet { signatureUCMValue in
                applySignatureUCMValue(signatureUCMValue)
            }
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private func applySignatureUCMValue(_ signatureUCMValue: UIImage) {
        guard imagesUCMValue.indices.contains(selectedPageUCMValue) else { return }
        let baseUCMValue = imagesUCMValue[selectedPageUCMValue]
        let rendererUCMValue = UIGraphicsImageRenderer(size: baseUCMValue.size)
        let mergedUCMValue = rendererUCMValue.image { _ in
            baseUCMValue.draw(in: CGRect(origin: .zero, size: baseUCMValue.size))
            let signatureWidthUCMValue = baseUCMValue.size.width * 0.32
            let signatureHeightUCMValue = signatureWidthUCMValue * signatureUCMValue.size.height / max(signatureUCMValue.size.width, 1)
            signatureUCMValue.draw(in: CGRect(
                x: baseUCMValue.size.width - signatureWidthUCMValue - baseUCMValue.size.width * 0.06,
                y: baseUCMValue.size.height - signatureHeightUCMValue - baseUCMValue.size.height * 0.06,
                width: signatureWidthUCMValue,
                height: signatureHeightUCMValue
            ))
        }
        imagesUCMValue[selectedPageUCMValue] = mergedUCMValue
        UCMToastCenter.shared.showUCMToast("签名已添加，保存后生效")
    }

    private func saveUCMValue() {
        guard let recordUCMValue = currentRecordUCMValue, !isSavingUCMValue else { return }
        isSavingUCMValue = true
        Task {
            defer { isSavingUCMValue = false }
            do {
                try await contextUCMValue.libraryUCMValue.ucmUpdateRecord(recordUCMValue, replacedImagesUCMValue: imagesUCMValue)
                await contextUCMValue.ucmReload()
                messageUCMValue = "签名已保存到文档。"
                showsMessageUCMValue = true
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
                showsMessageUCMValue = true
            }
        }
    }
}

struct IDPhotoUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    @State private var selectedPhotoUCMValue: PhotosPickerItem?
    @State private var sourceImageUCMValue: UIImage?
    @State private var resultImageUCMValue: UIImage?
    @State private var specUCMValue = UCMIDPhotoSpec.ucmAll[0]
    @State private var backgroundUCMValue: UCMIDPhotoBackground = .blue
    @State private var isGeneratingUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var showsPaywallUCMValue = false
    @State private var isSavingUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "证件照",
                trailingUCMValue: AnyView(
                    PhotosPicker(selection: $selectedPhotoUCMValue, matching: .images) {
                        Image(systemName: "photo")
                            .font(.system(size: 17))
                            .foregroundStyle(UCMTheme.brand)
                    }
                )
            )
            ScrollView {
                VStack(spacing: 14) {
                    if let resultImageUCMValue {
                        Image(uiImage: resultImageUCMValue)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 320)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .padding(.horizontal, 16)
                    } else if let sourceImageUCMValue {
                        Image(uiImage: sourceImageUCMValue)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .padding(.horizontal, 16)
                    } else {
                        PhotosPicker(selection: $selectedPhotoUCMValue, matching: .images) {
                            VStack(spacing: 10) {
                                Image(systemName: "person.crop.rectangle")
                                    .font(.system(size: 42, weight: .light))
                                    .foregroundStyle(UCMTheme.brand)
                                Text("选择一张正面人像照片")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Text("建议纯色背景、正对镜头、光线均匀")
                                    .font(.system(size: 11))
                                    .foregroundStyle(UCMTheme.textTertiary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                            .padding(.horizontal, 16)
                        }
                    }

                    if sourceImageUCMValue != nil {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("证件规格")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(UCMTheme.textPrimary)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                                ForEach(UCMIDPhotoSpec.ucmAll) { specCaseUCMValue in
                                    Button {
                                        specUCMValue = specCaseUCMValue
                                    } label: {
                                        VStack(spacing: 2) {
                                            Text(specCaseUCMValue.nameUCMValue)
                                                .font(.system(size: 12, weight: .medium))
                                            Text("\(specCaseUCMValue.widthMMUCMValue)×\(specCaseUCMValue.heightMMUCMValue)mm")
                                                .font(.system(size: 9))
                                        }
                                        .foregroundStyle(specUCMValue.id == specCaseUCMValue.id ? .white : UCMTheme.textSecondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(specUCMValue.id == specCaseUCMValue.id ? UCMTheme.brand : UCMTheme.listBackground)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(14)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                        .padding(.horizontal, 16)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("背景颜色")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(UCMTheme.textPrimary)
                            HStack(spacing: 12) {
                                ForEach(UCMIDPhotoBackground.allCases) { backgroundCaseUCMValue in
                                    Button {
                                        backgroundUCMValue = backgroundCaseUCMValue
                                    } label: {
                                        VStack(spacing: 3) {
                                            Circle()
                                                .fill(Color(uiColor: backgroundCaseUCMValue.ucmColor))
                                                .frame(width: 30, height: 30)
                                                .overlay(Circle().stroke(backgroundUCMValue == backgroundCaseUCMValue ? UCMTheme.brand : Color.gray.opacity(0.3), lineWidth: 2))
                                            Text(backgroundCaseUCMValue.ucmTitle)
                                                .font(.system(size: 9))
                                                .foregroundStyle(UCMTheme.textTertiary)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                        .padding(.horizontal, 16)

                        Button {
                            generateUCMValue()
                        } label: {
                            Text(isGeneratingUCMValue ? "生成中…" : "生成证件照")
                        }
                        .buttonStyle(UCMPrimaryButtonStyle(enabledUCMValue: !isGeneratingUCMValue))
                        .disabled(isGeneratingUCMValue)
                        .padding(.horizontal, 16)

                        if resultImageUCMValue != nil {
                            HStack(spacing: 12) {
                                Button {
                                    exportUCMValue()
                                } label: {
                                    Text(isSavingUCMValue ? "处理中…" : "保存并分享")
                                }
                                .buttonStyle(UCMPrimaryButtonStyle(enabledUCMValue: !isSavingUCMValue))
                                .disabled(isSavingUCMValue)
                            }
                            .padding(.horizontal, 16)
                        }
                        Text("会员每月可导出 2 次无水印证件照，本月已用 \(settingsUCMValue.ucmIDPhotoMonthlyUsed) 次。非会员导出会带品牌水印。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: selectedPhotoUCMValue) { itemUCMValue in
            guard let itemUCMValue else { return }
            Task {
                if let dataUCMValue = try? await itemUCMValue.loadTransferable(type: Data.self),
                   let imageUCMValue = UIImage(data: dataUCMValue) {
                    sourceImageUCMValue = imageUCMValue
                    resultImageUCMValue = nil
                }
            }
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
        .alert("会员权益", isPresented: $showsPaywallUCMValue) {
            Button("稍后再说", role: .cancel) {}
            Button("升级会员") { contextUCMValue.ucmPresentPaywall() }
        } message: {
            Text("本月会员导出次数已用完，升级或等待下月重置。非会员导出会带品牌水印。")
        }
    }

    private func generateUCMValue() {
        guard let sourceImageUCMValue else {
            messageUCMValue = "未选择图片"
            showsMessageUCMValue = true
            return
        }
        isGeneratingUCMValue = true
        Task {
            defer { isGeneratingUCMValue = false }
            let compositedUCMValue = contextUCMValue.idPhotoUCMValue.ucmComposite(
                foregroundUCMValue: sourceImageUCMValue,
                backgroundUCMValue: backgroundUCMValue.ucmColor
            ) ?? sourceImageUCMValue
            resultImageUCMValue = contextUCMValue.idPhotoUCMValue.ucmCroppedToSpec(compositedUCMValue, specUCMValue: specUCMValue)
        }
    }

    private func exportUCMValue() {
        guard let resultImageUCMValue, !isSavingUCMValue else { return }
        let isPremiumUCMValue = subscriptionUCMValue.isPremiumUCMValue
        if isPremiumUCMValue && settingsUCMValue.ucmIDPhotoMonthlyUsed >= 2 {
            showsPaywallUCMValue = true
            return
        }
        isSavingUCMValue = true
        var finalImageUCMValue = resultImageUCMValue
        if !isPremiumUCMValue {
            finalImageUCMValue = UCMImageProcessor.shared.ucmDrawingWatermark(
                on: resultImageUCMValue,
                textUCMValue: "文档扫描",
                colorUCMValue: .gray,
                opacityUCMValue: 0.25,
                fontSizeUCMValue: resultImageUCMValue.size.width * 0.05,
                angleUCMValue: 20,
                tileUCMValue: true
            )
        }
        UIImageWriteToSavedPhotosAlbum(finalImageUCMValue, nil, nil, nil)
        if isPremiumUCMValue {
            settingsUCMValue.ucmIncrementIDPhotoMonthly()
        }
        guard let dataUCMValue = finalImageUCMValue.jpegData(compressionQuality: 0.92),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "证件照-\(specUCMValue.nameUCMValue).jpg") else {
            isSavingUCMValue = false
            return
        }
        isSavingUCMValue = false
        contextUCMValue.ucmShare([urlUCMValue])
        UCMToastCenter.shared.showUCMToast("已保存到相册")
    }
}

struct PrintUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var didPrintUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "打印")
            if let recordUCMValue = selectedRecordIDUCMValue.flatMap({ contextUCMValue.ucmRecord($0) }) {
                ScrollView {
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            Image(systemName: "printer")
                                .font(.system(size: 30, weight: .light))
                                .foregroundStyle(UCMTheme.brand)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(recordUCMValue.recordUCMTitle)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Text("\(recordUCMValue.recordUCMPages.count) 页 · 使用系统打印")
                                    .font(.system(size: 11))
                                    .foregroundStyle(UCMTheme.textTertiary)
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                        Button {
                            let imagesUCMValue = recordUCMValue.recordUCMPages.compactMap {
                                contextUCMValue.libraryUCMValue.ucmImage(for: $0)
                            }
                            PrintUCMFeature.shared.ucmPrint(imagesUCMValue: imagesUCMValue, jobNameUCMValue: recordUCMValue.recordUCMTitle)
                            didPrintUCMValue = true
                        } label: {
                            Label("打开系统打印", systemImage: "printer.fill")
                        }
                        .buttonStyle(UCMPrimaryButtonStyle())
                        .padding(.horizontal, 16)
                        Text("打印由系统 AirPrint 面板完成，支持隔空打印与已配置的打印服务。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)
                }
            } else {
                UCMRecordPicker(titleUCMValue: "选择要打印的文档") { recordUCMValue in
                    selectedRecordIDUCMValue = recordUCMValue.id
                }
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue { selectedRecordIDUCMValue = recordIdentifierUCMValue }
        }
    }
}
