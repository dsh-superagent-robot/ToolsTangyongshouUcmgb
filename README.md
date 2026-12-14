# 文档扫描（ToolsTangyongshouUcmgb）

一款本地优先的原生 iOS 文档扫描与处理应用。基于《需求文档.md》实现，采用固定 **planN（微内核 + 静态功能模块）** 架构。

## 功能概览

- **扫描**：原生相机取景、网格、闪光灯、多页连拍、Vision 边框检测与透视裁切、12 档滤镜。
- **文档库**：多级文件夹、重命名、移动、删除、搜索、排序、导入（PDF / 图片 / Markdown / TXT）。
- **编辑**：页面排序、旋转、手写批注、马赛克、文字水印、手写签名、拼页、导出 PDF / 图片 / 长图、分享、打印。
- **文字识别**：Apple Vision 本地 OCR，单页/批量、语言选择、文本编辑、复制、TXT / Word 导出。
- **翻译**：项目指定 AI 多模型文本翻译接口（逐段、并发 2、失败重试）；Markdown 支持 Google ML Kit 离线翻译（手动源语言、语言包下载三态）。
- **Markdown**：编辑、预览、PDF / Word(HTML) 导出、全文翻译。
- **PDF 工具**：导入、合并、旋转/删除/提取页面、压缩、AES-256 加密、页码、水印、转图片、长图、系统打印。
- **隐私打码**：本地 OCR + 手机号/证件号/邮箱/银行卡规则、关键词擦除、全部文字擦除，另存脱敏副本。
- **AI 助手**：按指定 AI 问答接口实现 SSE 流式对话、思考过程、停止/复制/重试/分享与二次授权。
- **证件照**：人像分割换底、规格裁切、保存到相册与分享。
- **会员**：StoreKit 2 订阅、恢复购买、全屏订阅页、22 项权益说明；全程无账号注册/登录。
- **设置**：深浅色三档、扫描设置、权限管理、离线语言包、缓存清理、隐私与反馈。

## 架构

```text
ToolsTangyongshouUcmgb/
├── Sources/
│   ├── ApplicationRoot/       # App 入口与 Assembly
│   ├── BusinessModels/        # 记录、快照、变更、规则、模块契约
│   ├── KernelContracts/       # Commit 操作
│   ├── FeatureModules/        # 微内核、文档库、OCR、PDF、翻译、订阅等
│   ├── Persistence/           # 版本化原子 JSON 存储与媒体文件存储
│   ├── Networking/            # 通用网络层、翻译、AI、积分、反馈客户端
│   ├── Presentation/          # SwiftUI 页面、主题与导航
│   └── Resources/             # Assets、Info.plist、本地化
└── UITests/                   # 关键路径 UI 测试与截图证据
```

业务数据流：宿主（App）→ 模块目录（`ModuleUCMKernel`）→ 模块业务接口（`FeatureUCMAPI` / `FeatureUCMServiceAPI`）→ 私有存储（`FileUCMStorage`）。存储为带版本号的原子 JSON 快照，`expectedRevision` 提交防止并发覆盖。

## 构建

环境：Xcode 16+、iOS 16+、XcodeGen、CocoaPods。

```bash
xcodegen generate
pod install
```

交付构建使用仓库内 `Podfile`（包含 `GoogleMLKit/Translate 8.0.0` 与 `AliyunOSSiOS`）。Google ML Kit 8.0.0 只提供 x86_64 模拟器切片，Apple Silicon 模拟器无法链接；模拟器验证使用 `Podfile.simulator`（仅 `AliyunOSSiOS`），离线翻译在模拟器构建中回退为“组件未安装”提示。真机/Archive 构建使用完整 Podfile。

```bash
# 真机/归档构建（无需证书即可验证编译与链接）
xcodebuild -workspace ToolsTangyongshouUcmgb.xcworkspace -scheme ToolsTangyongshouUcmgb \
  -configuration Debug -destination 'generic/platform=iOS' \
  -derivedDataPath ./DerivedData CODE_SIGNING_ALLOWED=NO build

# 模拟器 UI 测试
xcodebuild test -workspace ToolsTangyongshouUcmgb.xcworkspace -scheme ToolsTangyongshouUcmgb \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -derivedDataPath ./DerivedData -resultBundlePath Verification/UITests-final.xcresult
```

`build/` 与 `DerivedData/` 为可再生构建目录，已被 Git 忽略。

## 验证证据

- `Verification/logs/`：设备构建、模拟器构建、UI 测试日志。
- `Verification/screenshots/`：从真实入口操作产生的截图（隐私同意、引导、首页、工具、文档、详情、编辑、OCR、会员、订阅、Markdown、AI、证件照、设置、权限）。
- `Verification/app-extension-validation.json`：构建产物扩展/设备家族校验。
- `Verification/acceptance-evidence.json`：需求 → 状态 → 证据索引。
- `功能调整清单.md`：依授权移除项及核查证据。
- `阶段四校验报告.md`：实现范围、验证结果与仍需使用者配置事项。

## 说明

- 应用不提供账号注册/登录；会员购买与恢复购买由 StoreKit 处理，无需应用账号。
- 所有用户可见文案为简体中文；文档内容、用户输入与文件名保留原文。
- 依赖与接口地址、凭据按项目配置获取；不在仓库提交运行时凭据。
