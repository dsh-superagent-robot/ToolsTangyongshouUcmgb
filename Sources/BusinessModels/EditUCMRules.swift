// Architecture: MicrokernelModules
// Layer: Domain
import Foundation

enum EditUCMRules {
    static func validateUCMSnapshot(_ currentUCMSnapshot: RecordsUCMSnapshot) throws {
        guard currentUCMSnapshot.recordUCMRevision >= 0 else { throw AppUCMError.corruptUCMData }
        guard Set(currentUCMSnapshot.storedUCMRecords.map(\.id)).count == currentUCMSnapshot.storedUCMRecords.count else {
            throw AppUCMError.duplicateUCMIdentifier
        }
        guard Set(currentUCMSnapshot.storedUCMFolders.map(\.id)).count == currentUCMSnapshot.storedUCMFolders.count else {
            throw AppUCMError.duplicateUCMIdentifier
        }
        guard currentUCMSnapshot.storedUCMRecords.allSatisfy({
            !$0.recordUCMTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }) else { throw AppUCMError.emptyUCMTitle }
        guard currentUCMSnapshot.storedUCMFolders.allSatisfy({
            !$0.folderUCMName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }) else { throw AppUCMError.emptyUCMTitle }
        let folderIDs = Set(currentUCMSnapshot.storedUCMFolders.map(\.id))
        guard currentUCMSnapshot.storedUCMFolders.allSatisfy({ folder in
            folder.folderUCMParentID.map(folderIDs.contains) ?? true
        }) else { throw AppUCMError.corruptUCMData }
    }

    static func applyUCMChange(_ applyUCMEdit: RecordsUCMChange, toUCMSource inputUCMSource: RecordsUCMSnapshot) throws -> RecordsUCMSnapshot {
        try validateUCMSnapshot(inputUCMSource)
        var nextUCMValue = inputUCMSource
        switch applyUCMEdit {
        case .saveUCMRecord(var currentUCMRecord):
            currentUCMRecord.recordUCMTitle = currentUCMRecord.recordUCMTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !currentUCMRecord.recordUCMTitle.isEmpty else { throw AppUCMError.emptyUCMTitle }
            currentUCMRecord.recordUCMUpdatedAt = Date()
            if let indexUCMValue = nextUCMValue.storedUCMRecords.firstIndex(where: { $0.id == currentUCMRecord.id }) {
                nextUCMValue.storedUCMRecords[indexUCMValue] = currentUCMRecord
            } else {
                nextUCMValue.storedUCMRecords.append(currentUCMRecord)
            }
        case .deleteUCMRecord(let recordUCMIdentifier):
            guard nextUCMValue.storedUCMRecords.contains(where: { $0.id == recordUCMIdentifier }) else {
                throw AppUCMError.notUCMFound
            }
            nextUCMValue.storedUCMRecords.removeAll { $0.id == recordUCMIdentifier }
        case .saveUCMFolder(var currentUCMFolder):
            currentUCMFolder.folderUCMName = currentUCMFolder.folderUCMName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !currentUCMFolder.folderUCMName.isEmpty else { throw AppUCMError.emptyUCMTitle }
            if let indexUCMValue = nextUCMValue.storedUCMFolders.firstIndex(where: { $0.id == currentUCMFolder.id }) {
                guard currentUCMFolder.folderUCMParentID != currentUCMFolder.id else { throw AppUCMError.invalidUCMRequest }
                nextUCMValue.storedUCMFolders[indexUCMValue] = currentUCMFolder
            } else {
                nextUCMValue.storedUCMFolders.append(currentUCMFolder)
            }
        case .deleteUCMFolder(let folderUCMIdentifier):
            guard nextUCMValue.storedUCMFolders.contains(where: { $0.id == folderUCMIdentifier }) else {
                throw AppUCMError.notUCMFound
            }
            nextUCMValue.storedUCMRecords.removeAll { $0.recordUCMFolderID == folderUCMIdentifier }
            nextUCMValue.storedUCMFolders.removeAll { $0.id == folderUCMIdentifier }
            for indexUCMValue in nextUCMValue.storedUCMFolders.indices
            where nextUCMValue.storedUCMFolders[indexUCMValue].folderUCMParentID == folderUCMIdentifier {
                nextUCMValue.storedUCMFolders[indexUCMValue].folderUCMParentID = nil
            }
        }
        return nextUCMValue
    }
}
