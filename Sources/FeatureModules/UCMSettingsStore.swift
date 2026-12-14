// Architecture: MicrokernelModules
// Layer: Application
import Foundation
import SwiftUI

@MainActor
final class UCMSettingsStore: ObservableObject {
    private let defaultsUCMValue = UserDefaults.standard

    @Published var hasAcceptedPrivacyUCMValue: Bool {
        didSet { defaultsUCMValue.set(hasAcceptedPrivacyUCMValue, forKey: "ucm.privacy.accepted") }
    }
    @Published var hasCompletedOnboardingUCMValue: Bool {
        didSet { defaultsUCMValue.set(hasCompletedOnboardingUCMValue, forKey: "ucm.onboarding.done") }
    }
    @Published var appearanceUCMValue: UCMAppearanceMode {
        didSet { defaultsUCMValue.set(appearanceUCMValue.rawValue, forKey: "ucm.appearance") }
    }
    @Published var autoCaptureUCMValue: Bool {
        didSet { defaultsUCMValue.set(autoCaptureUCMValue, forKey: "ucm.scan.autoCapture") }
    }
    @Published var showGridUCMValue: Bool {
        didSet { defaultsUCMValue.set(showGridUCMValue, forKey: "ucm.scan.grid") }
    }
    @Published var autoCropUCMValue: Bool {
        didSet { defaultsUCMValue.set(autoCropUCMValue, forKey: "ucm.scan.autoCrop") }
    }
    @Published var autoEnhanceUCMValue: Bool {
        didSet { defaultsUCMValue.set(autoEnhanceUCMValue, forKey: "ucm.scan.autoEnhance") }
    }
    @Published var saveScansToPhotosUCMValue: Bool {
        didSet { defaultsUCMValue.set(saveScansToPhotosUCMValue, forKey: "ucm.scan.savePhotos") }
    }
    @Published var scanQualityUCMValue: Int {
        didSet { defaultsUCMValue.set(scanQualityUCMValue, forKey: "ucm.scan.quality") }
    }
    @Published var defaultFilterUCMValue: String {
        didSet { defaultsUCMValue.set(defaultFilterUCMValue, forKey: "ucm.scan.filter") }
    }
    @Published var ocrLanguageUCMValue: String {
        didSet { defaultsUCMValue.set(ocrLanguageUCMValue, forKey: "ucm.ocr.language") }
    }
    @Published var offlineTranslationEnabledUCMValue: Bool {
        didSet { defaultsUCMValue.set(offlineTranslationEnabledUCMValue, forKey: "ucm.translate.offline") }
    }
    @Published var targetLanguageUCMValue: String {
        didSet { defaultsUCMValue.set(targetLanguageUCMValue, forKey: "ucm.translate.target") }
    }
    @Published var aiConsentUCMValue: Bool {
        didSet { defaultsUCMValue.set(aiConsentUCMValue, forKey: "ucm.ai.consent") }
    }
    @Published var hasSeenAIConsentUCMValue: Bool {
        didSet { defaultsUCMValue.set(hasSeenAIConsentUCMValue, forKey: "ucm.ai.consent.seen") }
    }
    @Published var defaultShowIDInfoUCMValue: Bool {
        didSet { defaultsUCMValue.set(defaultShowIDInfoUCMValue, forKey: "ucm.id.showInfo") }
    }
    @Published var watermarkTextUCMValue: String {
        didSet { defaultsUCMValue.set(watermarkTextUCMValue, forKey: "ucm.watermark.text") }
    }
    @Published var shareConsumedInfoUCMValue: Bool {
        didSet { defaultsUCMValue.set(shareConsumedInfoUCMValue, forKey: "ucm.privacy.shareConsumed") }
    }
    @Published var remindersEnabledUCMValue: Bool {
        didSet { defaultsUCMValue.set(remindersEnabledUCMValue, forKey: "ucm.reminders") }
    }

    init() {
        defaultsUCMValue.register(defaults: [
            "ucm.privacy.accepted": false,
            "ucm.onboarding.done": false,
            "ucm.appearance": 0,
            "ucm.scan.autoCapture": true,
            "ucm.scan.grid": true,
            "ucm.scan.autoCrop": true,
            "ucm.scan.autoEnhance": true,
            "ucm.scan.savePhotos": false,
            "ucm.scan.quality": 0,
            "ucm.scan.filter": UCMFilter.enhance.rawValue,
            "ucm.ocr.language": "zh-Hans",
            "ucm.translate.offline": false,
            "ucm.translate.target": "en",
            "ucm.ai.consent": false,
            "ucm.ai.consent.seen": false,
            "ucm.id.showInfo": false,
            "ucm.watermark.text": "内部资料",
            "ucm.privacy.shareConsumed": true,
            "ucm.reminders": true
        ])
        hasAcceptedPrivacyUCMValue = defaultsUCMValue.bool(forKey: "ucm.privacy.accepted")
        hasCompletedOnboardingUCMValue = defaultsUCMValue.bool(forKey: "ucm.onboarding.done")
        appearanceUCMValue = UCMAppearanceMode(rawValue: defaultsUCMValue.integer(forKey: "ucm.appearance")) ?? .system
        autoCaptureUCMValue = defaultsUCMValue.bool(forKey: "ucm.scan.autoCapture")
        showGridUCMValue = defaultsUCMValue.bool(forKey: "ucm.scan.grid")
        autoCropUCMValue = defaultsUCMValue.bool(forKey: "ucm.scan.autoCrop")
        autoEnhanceUCMValue = defaultsUCMValue.bool(forKey: "ucm.scan.autoEnhance")
        saveScansToPhotosUCMValue = defaultsUCMValue.bool(forKey: "ucm.scan.savePhotos")
        scanQualityUCMValue = defaultsUCMValue.integer(forKey: "ucm.scan.quality")
        defaultFilterUCMValue = defaultsUCMValue.string(forKey: "ucm.scan.filter") ?? UCMFilter.enhance.rawValue
        ocrLanguageUCMValue = defaultsUCMValue.string(forKey: "ucm.ocr.language") ?? "zh-Hans"
        offlineTranslationEnabledUCMValue = defaultsUCMValue.bool(forKey: "ucm.translate.offline")
        targetLanguageUCMValue = defaultsUCMValue.string(forKey: "ucm.translate.target") ?? "en"
        aiConsentUCMValue = defaultsUCMValue.bool(forKey: "ucm.ai.consent")
        hasSeenAIConsentUCMValue = defaultsUCMValue.bool(forKey: "ucm.ai.consent.seen")
        defaultShowIDInfoUCMValue = defaultsUCMValue.bool(forKey: "ucm.id.showInfo")
        watermarkTextUCMValue = defaultsUCMValue.string(forKey: "ucm.watermark.text") ?? "内部资料"
        shareConsumedInfoUCMValue = defaultsUCMValue.bool(forKey: "ucm.privacy.shareConsumed")
        remindersEnabledUCMValue = defaultsUCMValue.bool(forKey: "ucm.reminders")
    }

    var ucmOCRDailyUsed: Int {
        let keyUCMValue = "ucm.counter.ocr.\(ucmTodayKey)"
        return defaultsUCMValue.integer(forKey: keyUCMValue)
    }

    func ucmIncrementOCRDaily() {
        let keyUCMValue = "ucm.counter.ocr.\(ucmTodayKey)"
        defaultsUCMValue.set(defaultsUCMValue.integer(forKey: keyUCMValue) + 1, forKey: keyUCMValue)
    }

    var ucmIDPhotoMonthlyUsed: Int {
        defaultsUCMValue.integer(forKey: "ucm.counter.idphoto.\(ucmMonthKey)")
    }

    func ucmIncrementIDPhotoMonthly() {
        let keyUCMValue = "ucm.counter.idphoto.\(ucmMonthKey)"
        defaultsUCMValue.set(defaultsUCMValue.integer(forKey: keyUCMValue) + 1, forKey: keyUCMValue)
    }

    private var ucmTodayKey: String {
        let formatterUCMValue = DateFormatter()
        formatterUCMValue.dateFormat = "yyyyMMdd"
        return formatterUCMValue.string(from: Date())
    }

    private var ucmMonthKey: String {
        let formatterUCMValue = DateFormatter()
        formatterUCMValue.dateFormat = "yyyyMM"
        return formatterUCMValue.string(from: Date())
    }
}
