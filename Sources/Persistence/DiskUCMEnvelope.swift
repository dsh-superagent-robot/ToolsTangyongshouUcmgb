// Architecture: MicrokernelModules
// Layer: Data
import Foundation

struct DiskUCMEnvelope: Codable, Sendable {
    let schemaUCMVersion: Int
    let currentUCMSnapshot: RecordsUCMSnapshot

    private enum CodingKeys: String, CodingKey {
        case schemaUCMVersion = "schemaVersion"
        case currentUCMSnapshot = "snapshot"
    }
}

actor FileUCMStorage: RecordsUCMRepository {
    private let fileUCMURL: URL
    private var cachedUCMValue: RecordsUCMSnapshot?

    init(fileUCMURL: URL) { self.fileUCMURL = fileUCMURL }

    func loadUCMSnapshot() async throws -> RecordsUCMSnapshot {
        if let cachedUCMValue { return cachedUCMValue }
        guard FileManager.default.fileExists(atPath: fileUCMURL.path) else {
            let emptyUCMValue = RecordsUCMSnapshot(recordUCMRevision: 0, storedUCMRecords: [], storedUCMFolders: [])
            cachedUCMValue = emptyUCMValue
            return emptyUCMValue
        }
        let dataUCMValue = try Data(contentsOf: fileUCMURL)
        do {
            let envelopeUCMValue = try JSONDecoder.ucmDecoder.decode(DiskUCMEnvelope.self, from: dataUCMValue)
            guard envelopeUCMValue.schemaUCMVersion == 1 else { throw AppUCMError.corruptUCMData }
            try EditUCMRules.validateUCMSnapshot(envelopeUCMValue.currentUCMSnapshot)
            cachedUCMValue = envelopeUCMValue.currentUCMSnapshot
            return envelopeUCMValue.currentUCMSnapshot
        } catch let errorUCMValue as AppUCMError {
            throw errorUCMValue
        } catch {
            throw AppUCMError.corruptUCMData
        }
    }

    func commitUCMChange(_ candidateUCMValue: RecordsUCMSnapshot, expectedUCMRevision recordUCMRevision: Int) async throws -> RecordsUCMSnapshot {
        let savedUCMValue = try await loadUCMSnapshot()
        guard savedUCMValue.recordUCMRevision == recordUCMRevision,
              candidateUCMValue.recordUCMRevision == recordUCMRevision,
              recordUCMRevision < Int.max else { throw AppUCMError.conflictUCMValue }
        try EditUCMRules.validateUCMSnapshot(candidateUCMValue)
        var nextUCMValue = candidateUCMValue
        nextUCMValue.recordUCMRevision += 1
        let payloadUCMValue: Data
        do {
            payloadUCMValue = try JSONEncoder.ucmEncoder.encode(
                DiskUCMEnvelope(schemaUCMVersion: 1, currentUCMSnapshot: nextUCMValue)
            )
        } catch {
            throw AppUCMError.storageUCMFailed
        }
        do {
            try FileManager.default.createDirectory(
                at: fileUCMURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try payloadUCMValue.write(to: fileUCMURL, options: .atomic)
        } catch {
            throw AppUCMError.storageUCMFailed
        }
        cachedUCMValue = nextUCMValue
        return nextUCMValue
    }
}

extension JSONEncoder {
    static var ucmEncoder: JSONEncoder {
        let encoderUCMValue = JSONEncoder()
        encoderUCMValue.dateEncodingStrategy = .iso8601
        encoderUCMValue.outputFormatting = [.sortedKeys]
        return encoderUCMValue
    }
}

extension JSONDecoder {
    static var ucmDecoder: JSONDecoder {
        let decoderUCMValue = JSONDecoder()
        decoderUCMValue.dateDecodingStrategy = .iso8601
        return decoderUCMValue
    }
}
