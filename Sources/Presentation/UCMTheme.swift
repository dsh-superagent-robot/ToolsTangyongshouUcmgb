// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit

enum UCMTheme {
    static let brand = Color(hexUCMValue: 0x19BCAA)
    static let brandAlt = Color(hexUCMValue: 0x19BC9C)
    static let pageLight = Color(hexUCMValue: 0xF2F2F2)
    static let settingsLight = Color(hexUCMValue: 0xE8EEEF)
    static let listLight = Color(hexUCMValue: 0xEDEDED)
    static let cardLight = Color.white
    static let navDark = Color(hexUCMValue: 0x0A1425)
    static let cardDark = Color(hexUCMValue: 0x141E2D)
    static let barDark = Color(hexUCMValue: 0x1E2939)

    static let pageBackground = Color.ucmDynamic(light: 0xF2F2F2, dark: 0x0A1425)
    static let settingsBackground = Color.ucmDynamic(light: 0xE8EEEF, dark: 0x0A1425)
    static let listBackground = Color.ucmDynamic(light: 0xEDEDED, dark: 0x0A1425)
    static let cardBackground = Color.ucmDynamic(light: 0xFFFFFF, dark: 0x141E2D)
    static let cellBackground = Color.ucmDynamic(light: 0xFFFFFF, dark: 0x152032)
    static let barBackground = Color.ucmDynamic(light: 0xFFFFFF, dark: 0x1E2939)
    static let separator = Color.ucmDynamic(light: 0xD5D5D5, dark: 0x1E2839)

    static let textPrimary = Color.ucmDynamic(light: 0x212121, dark: 0xF1F1F1)
    static let textSecondary = Color.ucmDynamic(light: 0x455A6C, dark: 0x69737C)
    static let textTertiary = Color(hexUCMValue: 0xA0A0A0)
    static let textOnBrand = Color.white

    static let cornerSmall: CGFloat = 8
    static let cornerMedium: CGFloat = 12
    static let cornerLarge: CGFloat = 16
    static let contentPadding: CGFloat = 16
}

extension Color {
    init(hexUCMValue: UInt32, alphaUCMValue: Double = 1) {
        let redUCMValue = Double((hexUCMValue >> 16) & 0xFF) / 255
        let greenUCMValue = Double((hexUCMValue >> 8) & 0xFF) / 255
        let blueUCMValue = Double(hexUCMValue & 0xFF) / 255
        self.init(.sRGB, red: redUCMValue, green: greenUCMValue, blue: blueUCMValue, opacity: alphaUCMValue)
    }

    static func ucmDynamic(light lightUCMValue: UInt32, dark darkUCMValue: UInt32) -> Color {
        Color(uiColor: UIColor { traitsUCMValue in
            let hexUCMValue = traitsUCMValue.userInterfaceStyle == .dark ? darkUCMValue : lightUCMValue
            return UIColor(
                red: CGFloat((hexUCMValue >> 16) & 0xFF) / 255,
                green: CGFloat((hexUCMValue >> 8) & 0xFF) / 255,
                blue: CGFloat(hexUCMValue & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

enum UCMAppearanceMode: Int, CaseIterable, Identifiable, Sendable {
    case system = 0
    case light = 1
    case dark = 2

    var id: Int { rawValue }

    var ucmTitle: String {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色模式"
        case .dark: "深色模式"
        }
    }

    var ucmColorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

struct UCMCard<Content: View>: View {
    let contentUCMValue: Content

    init(@ViewBuilder contentUCMValue: () -> Content) {
        self.contentUCMValue = contentUCMValue()
    }

    var body: some View {
        contentUCMValue
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(UCMTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
    }
}

struct UCMEmptyState: View {
    let iconUCMValue: String
    let titleUCMValue: String
    var messageUCMValue: String? = nil

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: iconUCMValue)
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(UCMTheme.textTertiary)
            Text(titleUCMValue)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(UCMTheme.textPrimary)
            if let messageUCMValue {
                Text(messageUCMValue)
                    .font(.system(size: 13))
                    .foregroundStyle(UCMTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}

struct UCMTopBar: View {
    let titleUCMValue: String
    var subtitleUCMValue: String? = nil
    var trailingUCMValue: AnyView? = nil
    @Environment(\.dismiss) private var dismissUCMValue

    var body: some View {
        HStack(spacing: 12) {
            Button {
                dismissUCMValue()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("返回")
            VStack(alignment: .leading, spacing: 2) {
                Text(titleUCMValue)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                if let subtitleUCMValue {
                    Text(subtitleUCMValue)
                        .font(.system(size: 12))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
            }
            Spacer(minLength: 8)
            if let trailingUCMValue { trailingUCMValue }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(UCMTheme.pageBackground)
    }
}

struct UCMPrimaryButtonStyle: ButtonStyle {
    var enabledUCMValue: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(enabledUCMValue ? UCMTheme.brand : UCMTheme.textTertiary.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct UCMSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(UCMTheme.brand)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(UCMTheme.brand.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct UCMShareSheet: UIViewControllerRepresentable {
    let itemsUCMValue: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: itemsUCMValue, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

@MainActor
final class UCMToastCenter: ObservableObject {
    static let shared = UCMToastCenter()
    @Published var messageUCMValue: String?

    func showUCMToast(_ messageUCMValue: String) {
        self.messageUCMValue = messageUCMValue
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if self?.messageUCMValue == messageUCMValue { self?.messageUCMValue = nil }
        }
    }
}

struct UCMToastOverlay: ViewModifier {
    @ObservedObject var toastUCMValue = UCMToastCenter.shared

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let messageUCMValue = toastUCMValue.messageUCMValue {
                Text(messageUCMValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.78))
                    .clipShape(Capsule())
                    .padding(.bottom, 96)
                    .transition(.opacity)
                    .accessibilityAddTraits(.isStaticText)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: toastUCMValue.messageUCMValue)
    }
}

extension View {
    func ucmToast() -> some View { modifier(UCMToastOverlay()) }
}
