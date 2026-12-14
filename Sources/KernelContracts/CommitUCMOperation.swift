// Architecture: MicrokernelModules
// Layer: Kernel / Domain
import Foundation

enum CommitUCMOperation {
    static func runUCMOperation(
        _ dataUCMRepository: any RecordsUCMRepository,
        _ applyUCMEdit: RecordsUCMChange
    ) async throws -> RecordsUCMSnapshot {
        let inputUCMSource = try await dataUCMRepository.loadUCMSnapshot()
        let candidateUCMValue = try EditUCMRules.applyUCMChange(applyUCMEdit, toUCMSource: inputUCMSource)
        return try await dataUCMRepository.commitUCMChange(candidateUCMValue, expectedUCMRevision: inputUCMSource.recordUCMRevision)
    }
}
