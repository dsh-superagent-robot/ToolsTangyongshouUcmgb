// Architecture: MicrokernelModules
// Layer: Presentation
import Foundation
import UIKit

@MainActor
enum UCMDemoSeeder {
    static func seedUCMValueIfNeeded(contextUCMValue: AppUCMContext) async {
        guard ProcessInfo.processInfo.arguments.contains("-UCMSeedDemo"),
              contextUCMValue.snapshotUCMValue.storedUCMRecords.isEmpty else { return }
        _ = try? await contextUCMValue.ucmCreateFolder(nameUCMValue: "工作", parentUCMValue: nil)
        _ = try? await contextUCMValue.ucmCreateFolder(nameUCMValue: "发票", parentUCMValue: nil)
        await contextUCMValue.ucmReload()
        let workFolderUCMValue = contextUCMValue.foldersUCMValue.first { $0.folderUCMName == "工作" }?.id

        let contractPageOneUCMValue = makePageUCMValue(
            titleUCMValue: "采购合同",
            linesUCMValue: [
                "合同编号：HT-2026-0142",
                "甲方：星河科技有限公司",
                "乙方：远山供应链有限公司",
                "",
                "第一条 合作内容",
                "乙方向甲方提供办公设备与耗材，具体清单以附件为准。",
                "",
                "第二条 交付与验收",
                "乙方应在合同生效后十五个工作日内完成交付，甲方在收到",
                "货物后五个工作日内完成验收。",
                "",
                "第三条 付款方式",
                "验收合格后三十日内支付合同总金额的百分之九十，余款作为",
                "质保金于一年后支付。"
            ]
        )
        let contractPageTwoUCMValue = makePageUCMValue(
            titleUCMValue: "采购合同 · 附件一",
            linesUCMValue: [
                "设备清单",
                "1. 激光打印机  2 台",
                "2. 扫描仪      1 台",
                "3. 办公用纸    20 箱",
                "",
                "第四条 保密条款",
                "双方对在合作过程中知悉的对方商业秘密负有保密义务。",
                "",
                "第五条 争议解决",
                "因本合同产生的争议，双方应友好协商解决；协商不成的，",
                "提交合同签订地有管辖权的人民法院诉讼解决。"
            ]
        )
        _ = try? await contextUCMValue.ucmSaveScan(
            titleUCMValue: "采购合同",
            imagesUCMValue: [contractPageOneUCMValue, contractPageTwoUCMValue],
            folderIDUCMValue: workFolderUCMValue,
            filterUCMValue: .enhance
        )

        let whiteboardUCMValue = makePageUCMValue(
            titleUCMValue: "产品评审白板",
            linesUCMValue: [
                "本周重点",
                "• 完成扫描流程的自动裁边联调",
                "• 补齐 PDF 压缩与加密入口",
                "• 修复文档库重复刷新问题",
                "",
                "待确认",
                "1. 合同导出是否需要默认加水印",
                "2. 会员权益文案统一为中文",
                "3. 批量导入上限与错误提示"
            ]
        )
        _ = try? await contextUCMValue.ucmSaveScan(
            titleUCMValue: "产品评审白板",
            imagesUCMValue: [whiteboardUCMValue],
            folderIDUCMValue: nil,
            filterUCMValue: .original
        )

        let receiptUCMValue = makePageUCMValue(
            titleUCMValue: "电子发票",
            linesUCMValue: [
                "发票代码：031002100311",
                "发票号码：28461739",
                "开票日期：2026 年 12 月 08 日",
                "购买方：星河科技有限公司",
                "销售方：远山供应链有限公司",
                "",
                "项目名称            金额",
                "办公耗材            ¥ 1,280.00",
                "打印服务            ¥   460.00",
                "合计                ¥ 1,740.00"
            ]
        )
        _ = try? await contextUCMValue.ucmSaveScan(
            titleUCMValue: "电子发票-12月",
            imagesUCMValue: [receiptUCMValue],
            folderIDUCMValue: contextUCMValue.foldersUCMValue.first { $0.folderUCMName == "发票" }?.id,
            filterUCMValue: .original
        )

        _ = try? await contextUCMValue.libraryUCMValue.ucmSaveTextRecord(
            titleUCMValue: "会议纪要",
            kindUCMKind: .markdown,
            folderIDUCMValue: workFolderUCMValue,
            textUCMValue: """
            # 周会纪要

            ## 本周进度
            - 完成扫描与自动裁切
            - 完成 PDF 合并与压缩
            - 翻译链路联调中

            ## 下周计划
            1. 补齐证件照背景替换
            2. 完善离线语言包下载状态
            3. 整理验收证据
            """
        )
        await contextUCMValue.ucmReload()
    }

    private static func makePageUCMValue(titleUCMValue: String, linesUCMValue: [String]) -> UIImage {
        let sizeUCMValue = CGSize(width: 1240, height: 1754)
        return UIGraphicsImageRenderer(size: sizeUCMValue).image { rendererContextUCMValue in
            UIColor.white.setFill()
            rendererContextUCMValue.fill(CGRect(origin: .zero, size: sizeUCMValue))
            let marginUCMValue: CGFloat = 96
            let titleAttributesUCMValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 46, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            (titleUCMValue as NSString).draw(
                at: CGPoint(x: marginUCMValue, y: 120),
                withAttributes: titleAttributesUCMValue
            )
            let bodyAttributesUCMValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28),
                .foregroundColor: UIColor(white: 0.18, alpha: 1)
            ]
            var yUCMValue: CGFloat = 210
            for lineUCMValue in linesUCMValue {
                (lineUCMValue as NSString).draw(
                    at: CGPoint(x: marginUCMValue, y: yUCMValue),
                    withAttributes: bodyAttributesUCMValue
                )
                yUCMValue += 54
            }
            UIColor(white: 0.78, alpha: 1).setStroke()
            let pathUCMValue = UIBezierPath(rect: CGRect(x: 60, y: 60, width: 1120, height: 1634))
            pathUCMValue.lineWidth = 2
            pathUCMValue.stroke()
        }
    }
}
