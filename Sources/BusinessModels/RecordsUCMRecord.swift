// Architecture: MicrokernelModules
// Layer: Domain
import Foundation

enum UCMRecordKind: String, Codable, CaseIterable, Sendable {
    case scan
    case importedImage
    case pdf
    case markdown
    case text
    case idPhoto

    var ucmDisplayName: String {
        switch self {
        case .scan: "扫描件"
        case .importedImage: "图片"
        case .pdf: "PDF"
        case .markdown: "Markdown"
        case .text: "文本"
        case .idPhoto: "证件照"
        }
    }
}

struct UCMStoredPage: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var pageUCMImageName: String
    var pageUCMThumbnailName: String
    var pageUCMFilter: String
    var pageUCMRotation: Int
    var pageUCMAnnotationName: String?
    var pageUCMMosaicName: String?
    var pageUCMOCRText: String?
    var pageUCMSourceName: String?

    init(
        id: UUID = UUID(),
        pageUCMImageName: String,
        pageUCMThumbnailName: String,
        pageUCMFilter: String = "original",
        pageUCMRotation: Int = 0,
        pageUCMAnnotationName: String? = nil,
        pageUCMMosaicName: String? = nil,
        pageUCMOCRText: String? = nil,
        pageUCMSourceName: String? = nil
    ) {
        self.id = id
        self.pageUCMImageName = pageUCMImageName
        self.pageUCMThumbnailName = pageUCMThumbnailName
        self.pageUCMFilter = pageUCMFilter
        self.pageUCMRotation = pageUCMRotation
        self.pageUCMAnnotationName = pageUCMAnnotationName
        self.pageUCMMosaicName = pageUCMMosaicName
        self.pageUCMOCRText = pageUCMOCRText
        self.pageUCMSourceName = pageUCMSourceName
    }
}

struct RecordsUCMRecord: Codable, Equatable, Identifiable, Sendable {
    let id: UUID
    var recordUCMTitle: String
    var recordUCMCreatedAt: Date
    var recordUCMUpdatedAt: Date
    var recordUCMFolderID: UUID?
    var recordUCMTags: [String]
    var recordUCMKind: UCMRecordKind
    var recordUCMPages: [UCMStoredPage]
    var recordUCMMetadata: [String: String]
    var recordUCMText: String?
    var recordUCMImportedFileName: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case recordUCMTitle = "title"
        case recordUCMCreatedAt = "createdAt"
        case recordUCMUpdatedAt = "updatedAt"
        case recordUCMFolderID = "folderID"
        case recordUCMTags = "tags"
        case recordUCMKind = "kind"
        case recordUCMPages = "pages"
        case recordUCMMetadata = "metadata"
        case recordUCMText = "text"
        case recordUCMImportedFileName = "importedFileName"
    }

    init(
        id: UUID = UUID(),
        recordUCMTitle: String,
        recordUCMCreatedAt: Date = Date(),
        recordUCMUpdatedAt: Date = Date(),
        recordUCMFolderID: UUID? = nil,
        recordUCMTags: [String] = [],
        recordUCMKind: UCMRecordKind = .scan,
        recordUCMPages: [UCMStoredPage] = [],
        recordUCMMetadata: [String: String] = [:],
        recordUCMText: String? = nil,
        recordUCMImportedFileName: String? = nil
    ) {
        self.id = id
        self.recordUCMTitle = recordUCMTitle
        self.recordUCMCreatedAt = recordUCMCreatedAt
        self.recordUCMUpdatedAt = recordUCMUpdatedAt
        self.recordUCMFolderID = recordUCMFolderID
        self.recordUCMTags = recordUCMTags
        self.recordUCMKind = recordUCMKind
        self.recordUCMPages = recordUCMPages
        self.recordUCMMetadata = recordUCMMetadata
        self.recordUCMText = recordUCMText
        self.recordUCMImportedFileName = recordUCMImportedFileName
    }

    var ucmPageCount: Int { recordUCMPages.count }

    var ucmSubtitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_Hans_CN")
        formatter.dateFormat = "yyyy/MM/dd HH:mm"
        let count = recordUCMPages.isEmpty ? recordUCMKind.ucmDisplayName : "\(recordUCMPages.count) 页"
        return "\(count) · \(formatter.string(from: recordUCMUpdatedAt))"
    }
}

struct RecordsUCMFolder: Codable, Equatable, Identifiable, Sendable {
    let id: UUID
    var folderUCMName: String
    var folderUCMParentID: UUID?
    var folderUCMCreatedAt: Date
    var folderUCMIsSystem: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case folderUCMName = "name"
        case folderUCMParentID = "parentID"
        case folderUCMCreatedAt = "createdAt"
        case folderUCMIsSystem = "isSystem"
    }

    init(
        id: UUID = UUID(),
        folderUCMName: String,
        folderUCMParentID: UUID? = nil,
        folderUCMCreatedAt: Date = Date(),
        folderUCMIsSystem: Bool = false
    ) {
        self.id = id
        self.folderUCMName = folderUCMName
        self.folderUCMParentID = folderUCMParentID
        self.folderUCMCreatedAt = folderUCMCreatedAt
        self.folderUCMIsSystem = folderUCMIsSystem
    }
}
