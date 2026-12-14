// Architecture: MicrokernelModules
// Layer: Data
import Foundation

struct UCMDocumentFileStore: Sendable {
    let rootUCMURL: URL

    init(rootUCMURL: URL) {
        self.rootUCMURL = rootUCMURL
    }

    static func makeDefaultUCMStore() throws -> UCMDocumentFileStore {
        let supportUCMURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let identityUCMValue = Bundle.main.bundleIdentifier ?? "ToolsTangyongshouUcmgb"
        let rootUCMURL = supportUCMURL
            .appendingPathComponent(identityUCMValue, isDirectory: true)
            .appendingPathComponent("media", isDirectory: true)
        try FileManager.default.createDirectory(at: rootUCMURL, withIntermediateDirectories: true)
        return UCMDocumentFileStore(rootUCMURL: rootUCMURL)
    }

    func ucmURL(for nameUCMValue: String) -> URL {
        rootUCMURL.appendingPathComponent(nameUCMValue, isDirectory: false)
    }

    func ucmFileExists(_ nameUCMValue: String) -> Bool {
        FileManager.default.fileExists(atPath: ucmURL(for: nameUCMValue).path)
    }

    @discardableResult
    func ucmWrite(_ dataUCMValue: Data, nameUCMValue: String) throws -> String {
        try FileManager.default.createDirectory(at: rootUCMURL, withIntermediateDirectories: true)
        do {
            try dataUCMValue.write(to: ucmURL(for: nameUCMValue), options: .atomic)
        } catch {
            throw AppUCMError.storageUCMFailed
        }
        return nameUCMValue
    }

    func ucmRead(_ nameUCMValue: String) throws -> Data {
        do {
            return try Data(contentsOf: ucmURL(for: nameUCMValue))
        } catch {
            throw AppUCMError.notUCMFound
        }
    }

    func ucmRemove(_ nameUCMValue: String) {
        try? FileManager.default.removeItem(at: ucmURL(for: nameUCMValue))
    }

    func ucmRemove(namesUCMValue: [String]) {
        for nameUCMValue in namesUCMValue { ucmRemove(nameUCMValue) }
    }

    func ucmUniqueName(prefixUCMValue: String, extensionUCMValue: String = "jpg") -> String {
        "\(prefixUCMValue)-\(UUID().uuidString).\(extensionUCMValue)"
    }

    func ucmTotalBytes() -> Int64 {
        guard let enumeratorUCMValue = FileManager.default.enumerator(
            at: rootUCMURL,
            includingPropertiesForKeys: [.fileSizeKey]
        ) else { return 0 }
        var totalUCMValue: Int64 = 0
        for case let fileUCMURL as URL in enumeratorUCMValue {
            let valuesUCMValue = try? fileUCMURL.resourceValues(forKeys: [.fileSizeKey])
            totalUCMValue += Int64(valuesUCMValue?.fileSize ?? 0)
        }
        return totalUCMValue
    }

    func ucmRemoveAll() {
        guard let contentsUCMValue = try? FileManager.default.contentsOfDirectory(
            at: rootUCMURL,
            includingPropertiesForKeys: nil
        ) else { return }
        for fileUCMURL in contentsUCMValue {
            try? FileManager.default.removeItem(at: fileUCMURL)
        }
    }
}
