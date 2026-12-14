import XCTest

final class ToolsTangyongshouUcmgbUITests: XCTestCase {
    private var appUCMValue: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        appUCMValue = XCUIApplication()
        appUCMValue.launchArguments = ["-UCMSeedDemo"]
        appUCMValue.launch()
    }

    func testCriticalFlowsAndCaptureEvidence() throws {
        if appUCMValue.buttons["同意并继续"].waitForExistence(timeout: 10) {
            attachScreenshotUCMValue("01-privacy-consent")
            appUCMValue.buttons["同意并继续"].tap()
        }
        if appUCMValue.buttons["跳过"].waitForExistence(timeout: 6) {
            attachScreenshotUCMValue("02-onboarding")
            appUCMValue.buttons["跳过"].tap()
        }
        if appUCMValue.buttons.matching(NSPredicate(format: "label CONTAINS %@", "暂不")).firstMatch.waitForExistence(timeout: 6) {
            attachScreenshotUCMValue("03-onboarding-subscription")
            appUCMValue.buttons.matching(NSPredicate(format: "label CONTAINS %@", "暂不")).firstMatch.tap()
        }

        XCTAssertTrue(appUCMValue.buttons["扫描文档"].waitForExistence(timeout: 12), "首页应显示扫描入口")
        XCTAssertTrue(appUCMValue.tabBars.firstMatch.exists || appUCMValue.buttons["首页"].exists)
        attachScreenshotUCMValue("04-home-populated")

        appUCMValue.buttons["工具"].tap()
        XCTAssertTrue(tapLabelUCMValue("PDF 工具"), "工具页应能进入 PDF 工具")
        XCTAssertTrue(appUCMValue.staticTexts["PDF 工具箱"].waitForExistence(timeout: 5))
        XCTAssertFalse(appUCMValue.buttons["首页"].exists, "二级页面应隐藏底部 TabBar")
        XCTAssertEqual(appUCMValue.buttons.matching(identifier: "返回").count, 1, "二级页面应只有一个返回入口")
        attachScreenshotUCMValue("05-pdf-tools")
        tapBackUCMValue()

        XCTAssertTrue(tapLabelUCMValue("文字识别"))
        if appUCMValue.staticTexts["采购合同"].waitForExistence(timeout: 5) {
            appUCMValue.staticTexts["采购合同"].firstMatch.tap()
        }
        XCTAssertTrue(appUCMValue.staticTexts["识别结果"].waitForExistence(timeout: 6))
        attachScreenshotUCMValue("06-ocr-result")
        tapBackUCMValue()

        appUCMValue.buttons["文档"].tap()
        XCTAssertTrue(appUCMValue.staticTexts["文件夹"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("07-documents")
        if appUCMValue.staticTexts["工作"].firstMatch.waitForExistence(timeout: 5) {
            appUCMValue.staticTexts["工作"].firstMatch.tap()
        }
        if appUCMValue.staticTexts["采购合同"].firstMatch.waitForExistence(timeout: 5) {
            appUCMValue.staticTexts["采购合同"].firstMatch.tap()
            XCTAssertTrue(appUCMValue.buttons["编辑"].waitForExistence(timeout: 5))
            attachScreenshotUCMValue("08-document-detail")
            appUCMValue.buttons["编辑"].firstMatch.tap()
            XCTAssertTrue(appUCMValue.staticTexts["编辑文档"].waitForExistence(timeout: 6))
            attachScreenshotUCMValue("08b-editor")
            tapBackUCMValue()
            tapBackUCMValue()
            tapBackUCMValue()
        }

        appUCMValue.buttons["我的"].tap()
        XCTAssertTrue(appUCMValue.staticTexts["会员中心"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("09-me")
        appUCMValue.staticTexts["会员中心"].firstMatch.tap()
        XCTAssertTrue(appUCMValue.staticTexts["会员权益"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("10-membership-center")
        if appUCMValue.buttons["查看订阅方案"].waitForExistence(timeout: 3) {
            appUCMValue.buttons["查看订阅方案"].tap()
            XCTAssertTrue(appUCMValue.buttons["立即订阅"].waitForExistence(timeout: 5))
            attachScreenshotUCMValue("11-subscription-fullscreen")
            if appUCMValue.buttons["关闭"].exists {
                appUCMValue.buttons["关闭"].firstMatch.tap()
            }
        }
        tapBackUCMValue()

        appUCMValue.buttons["工具"].tap()
        XCTAssertTrue(tapLabelUCMValue("Markdown"))
        XCTAssertTrue(appUCMValue.staticTexts["新建 Markdown"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("12-markdown-editor")
        tapBackUCMValue()

        XCTAssertTrue(tapLabelUCMValue("AI 助手"))
        if appUCMValue.staticTexts["AI 服务数据授权"].waitForExistence(timeout: 5) {
            attachScreenshotUCMValue("13-ai-consent")
            appUCMValue.buttons["同意并继续"].tap()
        }
        XCTAssertTrue(appUCMValue.staticTexts["你好！可以问我关于文档处理的问题"].waitForExistence(timeout: 6))
        attachScreenshotUCMValue("14-ai-chat")
        tapBackUCMValue()

        XCTAssertTrue(tapLabelUCMValue("证件照"))
        XCTAssertTrue(appUCMValue.staticTexts["证件照"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("15-id-photo")
        tapBackUCMValue()

        appUCMValue.buttons["我的"].tap()
        appUCMValue.staticTexts["更多设置"].firstMatch.tap()
        XCTAssertTrue(appUCMValue.staticTexts["设置"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("16-settings")
        XCTAssertTrue(appUCMValue.staticTexts["权限管理"].exists)
        appUCMValue.staticTexts["权限管理"].firstMatch.tap()
        XCTAssertTrue(appUCMValue.staticTexts["权限管理"].waitForExistence(timeout: 5))
        attachScreenshotUCMValue("17-permissions")
        tapBackUCMValue()
        tapBackUCMValue()

        XCTAssertTrue(appUCMValue.buttons["文档"].exists)
    }

    private func tapLabelUCMValue(_ labelUCMValue: String) -> Bool {
        let buttonUCMValue = appUCMValue.buttons[labelUCMValue].firstMatch
        if buttonUCMValue.waitForExistence(timeout: 4) {
            buttonUCMValue.tap()
            return true
        }
        let textUCMValue = appUCMValue.staticTexts[labelUCMValue].firstMatch
        if textUCMValue.waitForExistence(timeout: 4) {
            textUCMValue.tap()
            return true
        }
        return false
    }

    private func tapBackUCMValue() {
        let backUCMValue = appUCMValue.buttons["返回"].firstMatch
        if backUCMValue.waitForExistence(timeout: 4) {
            backUCMValue.tap()
        } else {
            appUCMValue.swipeRight()
        }
    }

    private func attachScreenshotUCMValue(_ nameUCMValue: String) {
        let screenshotUCMValue = XCUIScreen.main.screenshot()
        let attachmentUCMValue = XCTAttachment(screenshot: screenshotUCMValue)
        attachmentUCMValue.name = nameUCMValue
        attachmentUCMValue.lifetime = .keepAlways
        add(attachmentUCMValue)
    }
}
