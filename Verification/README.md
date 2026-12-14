# Verification 证据说明

本目录保存真实构建、UI 交互与视觉证据，供交付追溯。

- `logs/build-device.log`：真机目标（generic/platform=iOS）完整构建日志，包含 GoogleMLKit/Translate 8.0.0 与 AliyunOSSiOS 链接。
- `logs/build-simulator.log`：模拟器构建日志（模拟器验证用 Podfile 仅含 AliyunOSSiOS；MLKit 8.0.0 无 arm64 模拟器切片，属上游约束）。
- `logs/pod-install.log`：CocoaPods 1.17.0 / XcodeGen 2.46.0 安装与解析结果。
- `logs/device-info-plist.txt`、`logs/device-frameworks.txt`、`logs/mlkit-symbol-count.txt`：设备构建产物 Info.plist、嵌入框架与 MLKit 符号检查。
- `logs/translation-api-check.txt`：按 AI 多模型文本翻译文档签名规则发起的真实请求结果（`code=0`，返回“你好”）。
- `logs/uitest-final.log`：XCUITest 真实入口操作日志（隐私同意 → 引导 → 首页 → 工具 → PDF → OCR → 文档 → 详情 → 编辑 → 会员 → 全屏订阅 → Markdown → AI → 证件照 → 设置 → 权限）。
- `screenshots/`：上述流程的逐页截图，编号与日志一致。
- `app-extension-validation.json`：构建产物扩展/设备家族校验（无扩展，`UIDeviceFamily=[1]`）。
- `screenshot-ocr.txt`：对截图的 OCR 文本抽取，用于核对中文文案与内容可达性。
- `tools/`：截图 OCR 与像素取样脚本源码（可复现）。

## 视觉核对限制

本执行环境所用模型不支持图像输入，无法直接“目视”截图。视觉核对采用：截图留档 + OCR 文本抽取 + 像素取样（底部安全区/TabBar 背景）+ XCUITest 元素断言。颜色、间距、字重等纯视觉观感仍存在人工复核缺口，已在 `阶段四校验报告.md` 与 `acceptance-evidence.json` 中如实标注。
