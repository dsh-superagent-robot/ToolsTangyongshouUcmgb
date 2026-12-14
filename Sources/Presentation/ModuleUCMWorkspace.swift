// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI

struct ModuleUCMWorkspace: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @State private var selectedTabUCMValue: UCMTab = .home
    @State private var homePathUCMValue = NavigationPath()
    @State private var toolsPathUCMValue = NavigationPath()
    @State private var documentsPathUCMValue = NavigationPath()
    @State private var mePathUCMValue = NavigationPath()

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
            if !isTabBarHidden {
                UCMTabBar(selectedTabUCMValue: $selectedTabUCMValue)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.2), value: isTabBarHidden)
        .fullScreenCover(item: $contextUCMValue.presentedScreenUCMValue) { screenUCMValue in
            switch screenUCMValue {
            case .scan:
                ScanUCMScreen()
                    .environmentObject(contextUCMValue)
            case .subscription:
                SubscriptionUCMScreen(onboardingUCMValue: false) {
                    contextUCMValue.presentedScreenUCMValue = nil
                }
                .environmentObject(contextUCMValue)
                .environmentObject(contextUCMValue.subscriptionUCMValue)
            }
        }
        .sheet(isPresented: $contextUCMValue.showsShareSheetUCMValue) {
            UCMShareSheet(itemsUCMValue: contextUCMValue.shareItemsUCMValue)
        }
        .task {
            await contextUCMValue.ucmReload()
            await contextUCMValue.subscriptionUCMValue.ucmLoadProducts()
            await contextUCMValue.pointsUCMValue.ucmRefresh()
        }
    }

    private var isTabBarHidden: Bool {
        switch selectedTabUCMValue {
        case .home: homePathUCMValue.count > 0
        case .tools: toolsPathUCMValue.count > 0
        case .documents: documentsPathUCMValue.count > 0
        case .me: mePathUCMValue.count > 0
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTabUCMValue {
        case .home:
            NavigationStack(path: $homePathUCMValue) {
                HomeUCMScreen()
                    .ucmDestinations()
            }
            .toolbar(.hidden, for: .navigationBar)
        case .tools:
            NavigationStack(path: $toolsPathUCMValue) {
                ToolsUCMScreen()
                    .ucmDestinations()
            }
            .toolbar(.hidden, for: .navigationBar)
        case .documents:
            NavigationStack(path: $documentsPathUCMValue) {
                DocumentsUCMScreen()
                    .ucmDestinations()
            }
            .toolbar(.hidden, for: .navigationBar)
        case .me:
            NavigationStack(path: $mePathUCMValue) {
                MeUCMScreen()
                    .ucmDestinations()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct UCMTabBar: View {
    @Binding var selectedTabUCMValue: UCMTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(UCMTab.allCases) { tabUCMValue in
                Button {
                    selectedTabUCMValue = tabUCMValue
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: selectedTabUCMValue == tabUCMValue
                              ? tabUCMValue.ucmIcon + ".fill"
                              : tabUCMValue.ucmIcon)
                            .font(.system(size: 21, weight: .regular))
                            .frame(height: 24)
                        Text(tabUCMValue.ucmTitle)
                            .font(.system(size: 10, weight: selectedTabUCMValue == tabUCMValue ? .semibold : .regular))
                    }
                    .foregroundStyle(selectedTabUCMValue == tabUCMValue ? UCMTheme.brand : UCMTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tabUCMValue.ucmTitle)
                .accessibilityAddTraits(selectedTabUCMValue == tabUCMValue ? .isSelected : [])
            }
        }
        .padding(.bottom, 2)
        .background(
            UCMTheme.barBackground
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(UCMTheme.separator)
                        .frame(height: 0.5)
                }
        )
    }
}

struct UCMDestinationHost: View {
    let routeUCMValue: UCMRoute
    @EnvironmentObject private var contextUCMValue: AppUCMContext

    var body: some View {
        switch routeUCMValue {
        case .document(let identifierUCMValue):
            if let recordUCMValue = contextUCMValue.ucmRecord(identifierUCMValue) {
                DocumentDetailUCMScreen(recordUCMValue: recordUCMValue)
            } else {
                UCMEmptyState(iconUCMValue: "doc", titleUCMValue: "文档已不存在", messageUCMValue: "可能已被删除，请返回文档库刷新。")
            }
        case .folder(let identifierUCMValue):
            FolderUCMScreen(folderUCMValue: contextUCMValue.ucmFolder(identifierUCMValue))
        case .editor(let identifierUCMValue):
            if let recordUCMValue = contextUCMValue.ucmRecord(identifierUCMValue) {
                EditorUCMScreen(recordUCMValue: recordUCMValue)
            } else {
                UCMEmptyState(iconUCMValue: "doc", titleUCMValue: "文档已不存在")
            }
        case .ocr(let identifierUCMValue):
            OCRUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .translation(let identifierUCMValue):
            TranslationUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .aiChat:
            AIChatUCMScreen()
        case .pdfTools:
            PDFToolsUCMScreen(recordIdentifierUCMValue: nil)
        case .pdfWorkbench(let identifierUCMValue):
            PDFToolsUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .markdown(let identifierUCMValue):
            MarkdownEditorUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .markdownNew:
            MarkdownEditorUCMScreen(recordIdentifierUCMValue: nil)
        case .redaction(let identifierUCMValue):
            RedactionUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .signature(let identifierUCMValue):
            SignatureUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .watermark(let identifierUCMValue):
            WatermarkUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .idPhoto:
            IDPhotoUCMScreen()
        case .print(let identifierUCMValue):
            PrintUCMScreen(recordIdentifierUCMValue: identifierUCMValue)
        case .settings:
            SettingsUCMScreen()
        case .scanSettings:
            ScanSettingsUCMScreen()
        case .permissions:
            PermissionsUCMScreen()
        case .feedback:
            FeedbackUCMScreen()
        case .privacy:
            PrivacyUCMScreen()
        case .membership:
            MembershipCenterUCMScreen()
        case .benefits:
            BenefitsUCMScreen()
        case .points:
            PointsUCMScreen()
        case .offlineLanguages:
            OfflineLanguagesUCMScreen()
        case .search:
            SearchUCMScreen()
        case .about:
            AboutUCMScreen()
        case .theme:
            ThemeUCMScreen()
        case .tools:
            ToolsUCMScreen()
                .padding(.bottom, 60)
        }
    }
}

private extension View {
    func ucmDestinations() -> some View {
        navigationDestination(for: UCMRoute.self) { routeUCMValue in
            UCMDestinationHost(routeUCMValue: routeUCMValue)
        }
    }
}
