// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation

struct UCMLanguage: Identifiable, Hashable, Sendable {
    let codeUCMValue: String
    let nameUCMValue: String
    let englishUCMValue: String

    var id: String { codeUCMValue }

    static let ucmSupported: [UCMLanguage] = [
        .init(codeUCMValue: "auto", nameUCMValue: "自动检测", englishUCMValue: "Auto Detect"),
        .init(codeUCMValue: "zh", nameUCMValue: "中文简体", englishUCMValue: "Chinese"),
        .init(codeUCMValue: "zh-Hant-tw", nameUCMValue: "中文繁体", englishUCMValue: "Chinese (HK)"),
        .init(codeUCMValue: "en", nameUCMValue: "英语", englishUCMValue: "English"),
        .init(codeUCMValue: "ja", nameUCMValue: "日语", englishUCMValue: "Japanese"),
        .init(codeUCMValue: "ko", nameUCMValue: "韩语", englishUCMValue: "Korean"),
        .init(codeUCMValue: "fr", nameUCMValue: "法语", englishUCMValue: "French"),
        .init(codeUCMValue: "de", nameUCMValue: "德语", englishUCMValue: "German"),
        .init(codeUCMValue: "es", nameUCMValue: "西班牙语", englishUCMValue: "Spanish"),
        .init(codeUCMValue: "ru", nameUCMValue: "俄语", englishUCMValue: "Russian"),
        .init(codeUCMValue: "ar", nameUCMValue: "阿拉伯语", englishUCMValue: "Arabic"),
        .init(codeUCMValue: "pt", nameUCMValue: "葡萄牙语", englishUCMValue: "Portuguese"),
        .init(codeUCMValue: "it", nameUCMValue: "意大利语", englishUCMValue: "Italian"),
        .init(codeUCMValue: "nl", nameUCMValue: "荷兰语", englishUCMValue: "Dutch"),
        .init(codeUCMValue: "pl", nameUCMValue: "波兰语", englishUCMValue: "Polish"),
        .init(codeUCMValue: "da", nameUCMValue: "丹麦语", englishUCMValue: "Danish"),
        .init(codeUCMValue: "fi", nameUCMValue: "芬兰语", englishUCMValue: "Finnish"),
        .init(codeUCMValue: "cs", nameUCMValue: "捷克语", englishUCMValue: "Czech"),
        .init(codeUCMValue: "ro", nameUCMValue: "罗马尼亚语", englishUCMValue: "Romanian"),
        .init(codeUCMValue: "ms", nameUCMValue: "马来语", englishUCMValue: "Malay"),
        .init(codeUCMValue: "th", nameUCMValue: "泰语", englishUCMValue: "Thai"),
        .init(codeUCMValue: "no", nameUCMValue: "挪威语", englishUCMValue: "Norwegian"),
        .init(codeUCMValue: "sv", nameUCMValue: "瑞典语", englishUCMValue: "Swedish"),
        .init(codeUCMValue: "vi", nameUCMValue: "越南语", englishUCMValue: "Vietnamese"),
        .init(codeUCMValue: "hi", nameUCMValue: "印地语", englishUCMValue: "Hindi"),
        .init(codeUCMValue: "id", nameUCMValue: "印尼语", englishUCMValue: "Indonesian"),
        .init(codeUCMValue: "tr", nameUCMValue: "土耳其语", englishUCMValue: "Turkish"),
        .init(codeUCMValue: "el", nameUCMValue: "希腊语", englishUCMValue: "Greek"),
        .init(codeUCMValue: "hu", nameUCMValue: "匈牙利语", englishUCMValue: "Hungarian"),
        .init(codeUCMValue: "hr", nameUCMValue: "克罗地亚语", englishUCMValue: "Croatian"),
        .init(codeUCMValue: "uk", nameUCMValue: "乌克兰语", englishUCMValue: "Ukrainian")
    ]

    static func ucmTargets(excluding sourceUCMValue: String) -> [UCMLanguage] {
        ucmSupported.filter { $0.codeUCMValue != "auto" && $0.codeUCMValue != sourceUCMValue }
    }
}
