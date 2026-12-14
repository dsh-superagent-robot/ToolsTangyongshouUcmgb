// Architecture: MicrokernelModules
// Layer: Domain
import Foundation

enum AppUCMError: Error, LocalizedError {
    case emptyUCMTitle
    case duplicateUCMIdentifier
    case notUCMFound
    case conflictUCMValue
    case corruptUCMData
    case operationUCMBusy
    case storageUCMFailed
    case permissionUCMDenied
    case unsupportedUCMOperation
    case invalidUCMRequest
    case networkUCMUnavailable
    case serverUCMFailure(String)
    case cancelledUCMOperation

    var errorDescription: String? {
        switch self {
        case .emptyUCMTitle: "请填写名称"
        case .duplicateUCMIdentifier: "数据标识重复"
        case .notUCMFound: "记录已不存在"
        case .conflictUCMValue: "数据已更新，请刷新后重试"
        case .corruptUCMData: "无法读取保存的数据"
        case .operationUCMBusy: "操作进行中，请稍后重试"
        case .storageUCMFailed: "保存失败，请检查存储空间后重试"
        case .permissionUCMDenied: "权限未开启，请前往系统设置允许访问"
        case .unsupportedUCMOperation: "当前版本暂不支持该操作"
        case .invalidUCMRequest: "请求参数无效"
        case .networkUCMUnavailable: "网络不可用，请检查连接后重试"
        case .serverUCMFailure(let message): message.isEmpty ? "服务异常，请稍后重试" : message
        case .cancelledUCMOperation: "操作已取消"
        }
    }
}
