// Architecture: MicrokernelModules
// Layer: Feature module / Data
import Foundation
import UIKit

struct RecordsUCMFeature: FeatureUCMAPI, FeatureUCMServiceAPI {
    let dataUCMRepository: any RecordsUCMRepository
    let fileUCMStore: UCMDocumentFileStore

    var serviceUCMIdentifier: String { "library" }

    init(dataUCMRepository: any RecordsUCMRepository, fileUCMStore: UCMDocumentFileStore) {
        self.dataUCMRepository = dataUCMRepository
        self.fileUCMStore = fileUCMStore
    }

    func loadUCMSnapshot() async throws -> RecordsUCMSnapshot {
        try await dataUCMRepository.loadUCMSnapshot()
    }

    func applyUCMChange(_ changeUCMValue: RecordsUCMChange) async throws -> RecordsUCMSnapshot {
        try await CommitUCMOperation.runUCMOperation(dataUCMRepository, changeUCMValue)
    }

    @MainActor
    func ucmSaveRecord(
        titleUCMValue: String,
        kindUCMValue: UCMRecordKind,
        folderIDUCMValue: UUID?,
        imagesUCMValue: [UIImage],
        filterUCMValue: UCMFilter,
        textUCMValue: String? = nil,
        metadataUCMValue: [String: String] = [:],
        tagsUCMValue: [String] = []
    ) async throws -> RecordsUCMRecord {
        guard !imagesUCMValue.isEmpty else { throw AppUCMError.invalidUCMRequest }
        var pageModelsUCMValue: [UCMStoredPage] = []
        var writtenNamesUCMValue: [String] = []
        do {
            for imageUCMValue in imagesUCMValue {
                let processedUCMValue = UCMImageProcessor.shared.ucmFilteredImage(imageUCMValue, filterUCMValue: filterUCMValue)
                guard let dataUCMValue = processedUCMValue.jpegData(compressionQuality: 0.86),
                      let thumbnailDataUCMValue = UCMImageProcessor.shared.ucmThumbnail(processedUCMValue).jpegData(compressionQuality: 0.72) else {
                    throw AppUCMError.storageUCMFailed
                }
                let imageNameUCMValue = fileUCMStore.ucmUniqueName(prefixUCMValue: "page")
                let thumbnailNameUCMValue = fileUCMStore.ucmUniqueName(prefixUCMValue: "thumb")
                try fileUCMStore.ucmWrite(dataUCMValue, nameUCMValue: imageNameUCMValue)
                writtenNamesUCMValue.append(imageNameUCMValue)
                try fileUCMStore.ucmWrite(thumbnailDataUCMValue, nameUCMValue: thumbnailNameUCMValue)
                writtenNamesUCMValue.append(thumbnailNameUCMValue)
                pageModelsUCMValue.append(UCMStoredPage(
                    pageUCMImageName: imageNameUCMValue,
                    pageUCMThumbnailName: thumbnailNameUCMValue,
                    pageUCMFilter: filterUCMValue.rawValue
                ))
            }
            let recordUCMValue = RecordsUCMRecord(
                recordUCMTitle: titleUCMValue,
                recordUCMFolderID: folderIDUCMValue,
                recordUCMTags: tagsUCMValue,
                recordUCMKind: kindUCMValue,
                recordUCMPages: pageModelsUCMValue,
                recordUCMMetadata: metadataUCMValue,
                recordUCMText: textUCMValue
            )
            _ = try await applyUCMChange(.saveUCMRecord(recordUCMValue))
            return recordUCMValue
        } catch {
            fileUCMStore.ucmRemove(namesUCMValue: writtenNamesUCMValue)
            throw error
        }
    }

    @MainActor
    func ucmSaveTextRecord(
        titleUCMValue: String,
        kindUCMKind: UCMRecordKind,
        folderIDUCMValue: UUID?,
        textUCMValue: String,
        metadataUCMValue: [String: String] = [:]
    ) async throws -> RecordsUCMRecord {
        let titleUCMValue = titleUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !titleUCMValue.isEmpty else { throw AppUCMError.emptyUCMTitle }
        let recordUCMValue = RecordsUCMRecord(
            recordUCMTitle: titleUCMValue,
            recordUCMFolderID: folderIDUCMValue,
            recordUCMKind: kindUCMKind,
            recordUCMPages: [],
            recordUCMMetadata: metadataUCMValue,
            recordUCMText: textUCMValue
        )
        _ = try await applyUCMChange(.saveUCMRecord(recordUCMValue))
        return recordUCMValue
    }

    @MainActor
    func ucmUpdateRecord(_ recordUCMValue: RecordsUCMRecord, replacedImagesUCMValue: [UIImage]? = nil) async throws {
        var updatedUCMValue = recordUCMValue
        if let replacedImagesUCMValue, !replacedImagesUCMValue.isEmpty {
            var newPagesUCMValue: [UCMStoredPage] = []
            var newNamesUCMValue: [String] = []
            for imageUCMValue in replacedImagesUCMValue {
                guard let dataUCMValue = imageUCMValue.jpegData(compressionQuality: 0.9),
                      let thumbnailDataUCMValue = UCMImageProcessor.shared.ucmThumbnail(imageUCMValue).jpegData(compressionQuality: 0.72) else {
                    fileUCMStore.ucmRemove(namesUCMValue: newNamesUCMValue)
                    throw AppUCMError.storageUCMFailed
                }
                let imageNameUCMValue = fileUCMStore.ucmUniqueName(prefixUCMValue: "page")
                let thumbnailNameUCMValue = fileUCMStore.ucmUniqueName(prefixUCMValue: "thumb")
                try fileUCMStore.ucmWrite(dataUCMValue, nameUCMValue: imageNameUCMValue)
                newNamesUCMValue.append(imageNameUCMValue)
                try fileUCMStore.ucmWrite(thumbnailDataUCMValue, nameUCMValue: thumbnailNameUCMValue)
                newNamesUCMValue.append(thumbnailNameUCMValue)
                newPagesUCMValue.append(UCMStoredPage(
                    pageUCMImageName: imageNameUCMValue,
                    pageUCMThumbnailName: thumbnailNameUCMValue,
                    pageUCMFilter: "original"
                ))
            }
            let oldNamesUCMValue = recordUCMValue.recordUCMPages.flatMap { pageUCMValue in
                [pageUCMValue.pageUCMImageName, pageUCMValue.pageUCMThumbnailName]
            }
            updatedUCMValue.recordUCMPages = newPagesUCMValue
            _ = try await applyUCMChange(.saveUCMRecord(updatedUCMValue))
            fileUCMStore.ucmRemove(namesUCMValue: oldNamesUCMValue)
            return
        }
        _ = try await applyUCMChange(.saveUCMRecord(updatedUCMValue))
    }

    @MainActor
    func ucmDeleteRecord(_ recordUCMValue: RecordsUCMRecord) async throws {
        _ = try await applyUCMChange(.deleteUCMRecord(recordUCMValue.id))
        let namesUCMValue = recordUCMValue.recordUCMPages.flatMap { pageUCMValue in
            [pageUCMValue.pageUCMImageName, pageUCMValue.pageUCMThumbnailName]
        }
        fileUCMStore.ucmRemove(namesUCMValue: namesUCMValue)
    }

    func ucmImage(for pageUCMValue: UCMStoredPage) -> UIImage? {
        guard let dataUCMValue = try? fileUCMStore.ucmRead(pageUCMValue.pageUCMImageName) else { return nil }
        return UIImage(data: dataUCMValue)
    }

    func ucmThumbnail(for pageUCMValue: UCMStoredPage) -> UIImage? {
        guard let dataUCMValue = try? fileUCMStore.ucmRead(pageUCMValue.pageUCMThumbnailName) else {
            return ucmImage(for: pageUCMValue)
        }
        return UIImage(data: dataUCMValue)
    }

    @MainActor
    func ucmCreateFolder(nameUCMValue: String, parentIDUCMValue: UUID?) async throws {
        let recordUCMValue = RecordsUCMFolder(folderUCMName: nameUCMValue, folderUCMParentID: parentIDUCMValue)
        _ = try await applyUCMChange(.saveUCMFolder(recordUCMValue))
    }

    @MainActor
    func ucmRenameFolder(_ folderUCMValue: RecordsUCMFolder, nameUCMValue: String) async throws {
        var updatedUCMValue = folderUCMValue
        updatedUCMValue.folderUCMName = nameUCMValue
        _ = try await applyUCMChange(.saveUCMFolder(updatedUCMValue))
    }

    @MainActor
    func ucmDeleteFolder(_ folderUCMValue: RecordsUCMFolder) async throws {
        _ = try await applyUCMChange(.deleteUCMFolder(folderUCMValue.id))
    }
}
