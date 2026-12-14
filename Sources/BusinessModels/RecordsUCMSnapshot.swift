// Architecture: MicrokernelModules
// Layer: Domain
import Foundation

enum RecordsUCMChange: Codable, Equatable, Sendable {
    case saveUCMRecord(RecordsUCMRecord)
    case deleteUCMRecord(UUID)
    case saveUCMFolder(RecordsUCMFolder)
    case deleteUCMFolder(UUID)

    private enum CodingKeys: String, CodingKey {
        case saveUCMRecord = "saveRecord"
        case deleteUCMRecord = "deleteRecord"
        case saveUCMFolder = "saveFolder"
        case deleteUCMFolder = "deleteFolder"
    }
}

struct RecordsUCMSnapshot: Codable, Equatable, Sendable {
    var recordUCMRevision: Int
    var storedUCMRecords: [RecordsUCMRecord]
    var storedUCMFolders: [RecordsUCMFolder]

    private enum CodingKeys: String, CodingKey {
        case recordUCMRevision = "revision"
        case storedUCMRecords = "records"
        case storedUCMFolders = "folders"
    }

    init(
        recordUCMRevision: Int = 0,
        storedUCMRecords: [RecordsUCMRecord] = [],
        storedUCMFolders: [RecordsUCMFolder] = []
    ) {
        self.recordUCMRevision = recordUCMRevision
        self.storedUCMRecords = storedUCMRecords
        self.storedUCMFolders = storedUCMFolders
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        recordUCMRevision = try container.decodeIfPresent(Int.self, forKey: .recordUCMRevision) ?? 0
        storedUCMRecords = try container.decodeIfPresent([RecordsUCMRecord].self, forKey: .storedUCMRecords) ?? []
        storedUCMFolders = try container.decodeIfPresent([RecordsUCMFolder].self, forKey: .storedUCMFolders) ?? []
    }
}
