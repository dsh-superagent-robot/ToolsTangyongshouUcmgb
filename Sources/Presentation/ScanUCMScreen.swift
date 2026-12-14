// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import AVFoundation
import UIKit
import PhotosUI

@MainActor
final class UCMCameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let sessionUCMValue = AVCaptureSession()
    private let outputUCMValue = AVCapturePhotoOutput()
    private var isConfiguredUCMValue = false
    private var isUsingFrontUCMValue = false

    @Published var capturedImageUCMValue: UIImage?
    @Published var authorizationUCMValue: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @Published var errorUCMValue: String?
    @Published var flashOnUCMValue = false
    @Published var isReadyUCMValue = false

    func configureUCMValue() async {
        guard !isConfiguredUCMValue else { return }
        let statusUCMValue = AVCaptureDevice.authorizationStatus(for: .video)
        authorizationUCMValue = statusUCMValue
        if statusUCMValue == .notDetermined {
            let grantedUCMValue = await AVCaptureDevice.requestAccess(for: .video)
            authorizationUCMValue = grantedUCMValue ? .authorized : .denied
            guard grantedUCMValue else { return }
        }
        guard authorizationUCMValue == .authorized else { return }
        sessionUCMValue.beginConfiguration()
        sessionUCMValue.sessionPreset = .photo
        defer { sessionUCMValue.commitConfiguration() }
        guard let deviceUCMValue = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let inputUCMValue = try? AVCaptureDeviceInput(device: deviceUCMValue),
              sessionUCMValue.canAddInput(inputUCMValue),
              sessionUCMValue.canAddOutput(outputUCMValue) else {
            errorUCMValue = "无法启动相机，请稍后重试"
            return
        }
        sessionUCMValue.addInput(inputUCMValue)
        sessionUCMValue.addOutput(outputUCMValue)
        isConfiguredUCMValue = true
    }

    func startUCMValue() {
        guard isConfiguredUCMValue, !sessionUCMValue.isRunning else { return }
        sessionUCMValue.startRunning()
        isReadyUCMValue = sessionUCMValue.isRunning
    }

    func stopUCMValue() {
        guard sessionUCMValue.isRunning else { return }
        sessionUCMValue.stopRunning()
        isReadyUCMValue = false
    }

    func captureUCMValue() {
        guard isConfiguredUCMValue, sessionUCMValue.isRunning else { return }
        let settingsUCMValue = AVCapturePhotoSettings()
        settingsUCMValue.flashMode = .off
        outputUCMValue.capturePhoto(with: settingsUCMValue, delegate: self)
    }

    func toggleFlashUCMValue() {
        guard let deviceUCMValue = currentDeviceUCMValue() else { return }
        do {
            try deviceUCMValue.lockForConfiguration()
            if deviceUCMValue.hasTorch {
                deviceUCMValue.torchMode = flashOnUCMValue ? .off : .on
                flashOnUCMValue.toggle()
            }
            deviceUCMValue.unlockForConfiguration()
        } catch {
            errorUCMValue = "闪光灯不可用"
        }
    }

    func flipUCMValue() {
        guard let currentInputUCMValue = sessionUCMValue.inputs.first as? AVCaptureDeviceInput else { return }
        let newPositionUCMValue: AVCaptureDevice.Position = currentInputUCMValue.device.position == .back ? .front : .back
        guard let newDeviceUCMValue = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPositionUCMValue),
              let newInputUCMValue = try? AVCaptureDeviceInput(device: newDeviceUCMValue) else { return }
        sessionUCMValue.beginConfiguration()
        sessionUCMValue.removeInput(currentInputUCMValue)
        if sessionUCMValue.canAddInput(newInputUCMValue) {
            sessionUCMValue.addInput(newInputUCMValue)
            isUsingFrontUCMValue = newPositionUCMValue == .front
        } else {
            sessionUCMValue.addInput(currentInputUCMValue)
        }
        sessionUCMValue.commitConfiguration()
    }

    private func currentDeviceUCMValue() -> AVCaptureDevice? {
        (sessionUCMValue.inputs.first as? AVCaptureDeviceInput)?.device
    }

    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard error == nil, let dataUCMValue = photo.fileDataRepresentation(),
              let imageUCMValue = UIImage(data: dataUCMValue) else {
            Task { @MainActor [weak self] in
                self?.errorUCMValue = "拍照失败，请重试"
            }
            return
        }
        Task { @MainActor [weak self] in
            self?.capturedImageUCMValue = imageUCMValue
        }
    }
}

struct UCMCameraPreview: UIViewRepresentable {
    let sessionUCMValue: AVCaptureSession

    func makeUIView(context: Context) -> UCMCameraPreviewUIView {
        let viewUCMValue = UCMCameraPreviewUIView()
        viewUCMValue.previewLayer.session = sessionUCMValue
        viewUCMValue.previewLayer.videoGravity = .resizeAspectFill
        return viewUCMValue
    }

    func updateUIView(_ uiView: UCMCameraPreviewUIView, context: Context) {
        uiView.previewLayer.session = sessionUCMValue
    }
}

final class UCMCameraPreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

struct ScanUCMScreen: View {
    @Environment(\.dismiss) private var dismissUCMValue
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @StateObject private var cameraUCMValue = UCMCameraModel()
    @State private var pagesUCMValue: [UIImage] = []
    @State private var selectedModeUCMValue = 0
    @State private var showsGridUCMValue = true
    @State private var showsPreviewUCMValue = false
    @State private var selectedPhotosUCMValue: [PhotosPickerItem] = []
    @State private var showsPhotosPickerUCMValue = false
    @State private var showsPermissionAlertUCMValue = false

    private let modesUCMValue: [(String, String)] = [
        ("单张", "doc.viewfinder"),
        ("批量", "square.stack.3d.up"),
        ("文档", "doc.text.viewfinder"),
        ("证件卡", "person.crop.rectangle"),
        ("白板", "rectangle"),
        ("书本", "book"),
        ("题目", "list.bullet.rectangle"),
        ("翻译", "character.bubble")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                if cameraUCMValue.authorizationUCMValue == .authorized {
                    UCMCameraPreview(sessionUCMValue: cameraUCMValue.sessionUCMValue)
                        .ignoresSafeArea()
                    gridOverlay
                    captureFrame
                } else {
                    permissionView
                }
                VStack {
                    topBar
                    Spacer()
                    bottomBar
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showsPreviewUCMValue) {
                ScanPreviewUCMScreen(pagesUCMValue: pagesUCMValue) {
                    contextUCMValue.presentedScreenUCMValue = nil
                }
            }
        }
        .task {
            await cameraUCMValue.configureUCMValue()
            cameraUCMValue.startUCMValue()
            showsGridUCMValue = settingsUCMValue.showGridUCMValue
        }
        .onDisappear {
            cameraUCMValue.stopUCMValue()
        }
        .onChange(of: cameraUCMValue.capturedImageUCMValue) { imageUCMValue in
            guard let imageUCMValue else { return }
            cameraUCMValue.capturedImageUCMValue = nil
            appendPageUCMValue(imageUCMValue)
        }
        .photosPicker(isPresented: $showsPhotosPickerUCMValue, selection: $selectedPhotosUCMValue, maxSelectionCount: 30, matching: .images)
        .onChange(of: selectedPhotosUCMValue) { itemsUCMValue in
            guard !itemsUCMValue.isEmpty else { return }
            Task {
                for itemUCMValue in itemsUCMValue {
                    if let dataUCMValue = try? await itemUCMValue.loadTransferable(type: Data.self),
                       let imageUCMValue = UIImage(data: dataUCMValue) {
                        pagesUCMValue.append(imageUCMValue)
                    }
                }
                selectedPhotosUCMValue = []
            }
        }
        .alert("需要相机权限", isPresented: $showsPermissionAlertUCMValue) {
            Button("取消", role: .cancel) {}
            Button("前往设置") {
                if let urlUCMValue = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(urlUCMValue)
                }
            }
        } message: {
            Text("拍摄文档需要访问相机，请前往 设置 > 文档扫描 开启相机权限。")
        }
        .alert("提示", isPresented: Binding(
            get: { cameraUCMValue.errorUCMValue != nil },
            set: { if !$0 { cameraUCMValue.errorUCMValue = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(cameraUCMValue.errorUCMValue ?? "")
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                dismissUCMValue()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.35))
                    .clipShape(Circle())
            }
            .accessibilityLabel("关闭")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(modesUCMValue.enumerated()), id: \.offset) { indexUCMValue, modeUCMValue in
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selectedModeUCMValue = indexUCMValue
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: modeUCMValue.1)
                                    .font(.system(size: 12))
                                Text(modeUCMValue.0)
                                    .font(.system(size: 12, weight: .medium))
                            }
                            .foregroundStyle(selectedModeUCMValue == indexUCMValue ? .black : .white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(selectedModeUCMValue == indexUCMValue ? Color.white : Color.black.opacity(0.35))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
            Button {
                cameraUCMValue.toggleFlashUCMValue()
            } label: {
                Image(systemName: cameraUCMValue.flashOnUCMValue ? "bolt.fill" : "bolt.slash")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.35))
                    .clipShape(Circle())
            }
            .accessibilityLabel("闪光灯")
            Button {
                cameraUCMValue.flipUCMValue()
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath.camera")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.35))
                    .clipShape(Circle())
            }
            .accessibilityLabel("切换摄像头")
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var gridOverlay: some View {
        GeometryReader { proxyUCMValue in
            if showsGridUCMValue {
                Path { pathUCMValue in
                    let widthUCMValue = proxyUCMValue.size.width
                    let heightUCMValue = proxyUCMValue.size.height
                    for indexUCMValue in 1..<3 {
                        let xUCMValue = widthUCMValue * CGFloat(indexUCMValue) / 3
                        pathUCMValue.move(to: CGPoint(x: xUCMValue, y: 0))
                        pathUCMValue.addLine(to: CGPoint(x: xUCMValue, y: heightUCMValue))
                        let yUCMValue = heightUCMValue * CGFloat(indexUCMValue) / 3
                        pathUCMValue.move(to: CGPoint(x: 0, y: yUCMValue))
                        pathUCMValue.addLine(to: CGPoint(x: widthUCMValue, y: yUCMValue))
                    }
                }
                .stroke(Color.white.opacity(0.35), lineWidth: 0.6)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private var captureFrame: some View {
        GeometryReader { proxyUCMValue in
            let insetUCMValue = proxyUCMValue.size.width * 0.06
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(UCMTheme.brand.opacity(0.9), lineWidth: 2)
                .padding(.horizontal, insetUCMValue)
                .frame(height: proxyUCMValue.size.height * 0.62)
                .position(x: proxyUCMValue.size.width / 2, y: proxyUCMValue.size.height * 0.46)
        }
        .allowsHitTesting(false)
    }

    private var permissionView: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.fill")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(UCMTheme.brand)
            Text("需要相机权限")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
            Text("拍摄文档需要访问相机，请前往 设置 > 文档扫描 开启相机权限。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Button {
                if let urlUCMValue = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(urlUCMValue)
                }
            } label: {
                Text("前往设置")
            }
            .buttonStyle(UCMPrimaryButtonStyle())
            .padding(.horizontal, 40)
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.94))
    }

    private var bottomBar: some View {
        VStack(spacing: 14) {
            if !pagesUCMValue.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(pagesUCMValue.enumerated()), id: \.offset) { indexUCMValue, imageUCMValue in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: imageUCMValue)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 46, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                                Button {
                                    pagesUCMValue.remove(at: indexUCMValue)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 14))
                                        .foregroundStyle(.white, .black.opacity(0.55))
                                }
                                .offset(x: 6, y: -6)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }
            HStack {
                Button {
                    showsPhotosPickerUCMValue = true
                } label: {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 19, weight: .light))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.white.opacity(0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .accessibilityLabel("从相册导入")
                Spacer()
                Button {
                    cameraUCMValue.captureUCMValue()
                } label: {
                    ZStack {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(width: 72, height: 72)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 58, height: 58)
                    }
                }
                .accessibilityLabel("拍摄")
                Spacer()
                HStack(spacing: 10) {
                    Button {
                        showsGridUCMValue.toggle()
                        settingsUCMValue.showGridUCMValue = showsGridUCMValue
                    } label: {
                        Image(systemName: showsGridUCMValue ? "grid" : "grid.circle")
                            .font(.system(size: 19, weight: .light))
                            .foregroundStyle(.white)
                    }
                    .accessibilityLabel("网格")
                    Button {
                        guard !pagesUCMValue.isEmpty else {
                            UCMToastCenter.shared.showUCMToast("请先拍摄至少一页")
                            return
                        }
                        showsPreviewUCMValue = true
                    } label: {
                        Text("完成\(pagesUCMValue.isEmpty ? "" : " \(pagesUCMValue.count)")")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Color.white)
                            .clipShape(Capsule())
                    }
                }
                .frame(width: 96, alignment: .trailing)
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 18)
        .padding(.top, 8)
        .background(
            LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        )
    }

    private func appendPageUCMValue(_ imageUCMValue: UIImage) {
        var processedUCMValue = imageUCMValue
        if settingsUCMValue.autoCropUCMValue,
           let quadUCMValue = UCMImageProcessor.shared.ucmDetectDocumentQuad(imageUCMValue) {
            processedUCMValue = UCMImageProcessor.shared.ucmPerspectiveCorrected(imageUCMValue, quadUCMValue: quadUCMValue)
        }
        pagesUCMValue.append(processedUCMValue)
        if pagesUCMValue.count >= 50 {
            UCMToastCenter.shared.showUCMToast("单次最多拍摄 50 页")
        }
        if selectedModeUCMValue == 0 && pagesUCMValue.count == 1 {
            showsPreviewUCMValue = true
        }
    }
}

struct ScanPreviewUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @Environment(\.dismiss) private var dismissUCMValue
    let pagesUCMValue: [UIImage]
    let onSavedUCMValue: () -> Void
    @State private var selectedFilterUCMValue: UCMFilter
    @State private var isSavingUCMValue = false
    @State private var errorUCMValue: String?
    @State private var titleUCMValue = "扫描 \(Date().ucmShortTimeText)"

    init(pagesUCMValue: [UIImage], onSavedUCMValue: @escaping () -> Void) {
        self.pagesUCMValue = pagesUCMValue
        self.onSavedUCMValue = onSavedUCMValue
        _selectedFilterUCMValue = State(initialValue: UCMFilter(rawValue: UserDefaults.standard.string(forKey: "ucm.scan.filter") ?? "") ?? .enhance)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "预览", subtitleUCMValue: "\(pagesUCMValue.count) 页")
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Array(pagesUCMValue.enumerated()), id: \.offset) { indexUCMValue, imageUCMValue in
                                ZStack(alignment: .topLeading) {
                                    Image(uiImage: UCMImageProcessor.shared.ucmFilteredImage(imageUCMValue, filterUCMValue: selectedFilterUCMValue))
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 260)
                                        .background(Color.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    Text("\(indexUCMValue + 1)")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(.white)
                                        .padding(5)
                                        .background(Color.black.opacity(0.55))
                                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                                        .padding(6)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("滤镜")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                            ForEach(UCMFilter.allCases) { filterUCMValue in
                                Button {
                                    selectedFilterUCMValue = filterUCMValue
                                } label: {
                                    VStack(spacing: 5) {
                                        Image(systemName: filterUCMValue.ucmSystemIcon)
                                            .font(.system(size: 17, weight: .light))
                                        Text(filterUCMValue.ucmTitle)
                                            .font(.system(size: 10))
                                            .lineLimit(1)
                                    }
                                    .foregroundStyle(selectedFilterUCMValue == filterUCMValue ? .white : UCMTheme.textSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(selectedFilterUCMValue == filterUCMValue ? UCMTheme.brand : UCMTheme.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("文档名称")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textTertiary)
                        TextField("文档名称", text: $titleUCMValue)
                            .font(.system(size: 14))
                            .padding(12)
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .padding(.horizontal, 16)
                    if let errorUCMValue {
                        Text(errorUCMValue)
                            .font(.system(size: 12))
                            .foregroundStyle(.red)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 12)
            }
            HStack(spacing: 12) {
                Button {
                    dismissUCMValue()
                } label: {
                    Text("继续拍摄")
                }
                .buttonStyle(UCMSecondaryButtonStyle())
                Button {
                    saveUCMValue()
                } label: {
                    Text(isSavingUCMValue ? "保存中…" : "保存")
                }
                .buttonStyle(UCMPrimaryButtonStyle(enabledUCMValue: !isSavingUCMValue))
                .disabled(isSavingUCMValue)
            }
            .padding(16)
            .background(UCMTheme.barBackground)
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func saveUCMValue() {
        guard !isSavingUCMValue else { return }
        isSavingUCMValue = true
        errorUCMValue = nil
        Task {
            defer { isSavingUCMValue = false }
            do {
                try await contextUCMValue.ucmSaveScan(
                    titleUCMValue: titleUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "扫描文档" : titleUCMValue,
                    imagesUCMValue: pagesUCMValue,
                    folderIDUCMValue: contextUCMValue.currentFolderIDUCMValue,
                    filterUCMValue: selectedFilterUCMValue
                )
                onSavedUCMValue()
                UCMToastCenter.shared.showUCMToast("文档已保存")
            } catch {
                errorUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
            }
        }
    }
}

extension Date {
    var ucmShortTimeText: String {
        let formatterUCMValue = DateFormatter()
        formatterUCMValue.locale = Locale(identifier: "zh_Hans_CN")
        formatterUCMValue.dateFormat = "MM-dd HH:mm"
        return formatterUCMValue.string(from: self)
    }
}
