// Architecture: MicrokernelModules
// Layer: Domain
import Foundation

protocol RecordsUCMRepository: Sendable {
    func loadUCMSnapshot() async throws -> RecordsUCMSnapshot
    func commitUCMChange(_ candidateUCMValue: RecordsUCMSnapshot, expectedUCMRevision recordUCMRevision: Int) async throws -> RecordsUCMSnapshot
}

protocol FeatureUCMAPI: Sendable {
    func loadUCMSnapshot() async throws -> RecordsUCMSnapshot
    func applyUCMChange(_ changeUCMValue: RecordsUCMChange) async throws -> RecordsUCMSnapshot
}

protocol FeatureUCMServiceAPI: Sendable {
    var serviceUCMIdentifier: String { get }
}

struct FeatureUCMModule: Sendable {
    let moduleUCMIdentifier: String
    let moduleUCMTitle: String
    let activeUCMFeature: any FeatureUCMServiceAPI
}

struct ModuleUCMKernel: Sendable {
    private(set) var modulesUCMValue: [String: FeatureUCMModule] = [:]

    init() {}

    mutating func registerUCMModule(_ moduleUCMValue: FeatureUCMModule) throws {
        guard modulesUCMValue[moduleUCMValue.moduleUCMIdentifier] == nil else {
            throw AppUCMError.duplicateUCMIdentifier
        }
        modulesUCMValue[moduleUCMValue.moduleUCMIdentifier] = moduleUCMValue
    }

    func resolveUCMModule(_ moduleUCMIdentifier: String) throws -> any FeatureUCMServiceAPI {
        guard let moduleUCMValue = modulesUCMValue[moduleUCMIdentifier] else { throw AppUCMError.notUCMFound }
        return moduleUCMValue.activeUCMFeature
    }

    func resolveUCMModuleValue(_ moduleUCMIdentifier: String) throws -> FeatureUCMModule {
        guard let moduleUCMValue = modulesUCMValue[moduleUCMIdentifier] else { throw AppUCMError.notUCMFound }
        return moduleUCMValue
    }

    var moduleUCMIdentifiers: [String] {
        modulesUCMValue.keys.sorted()
    }
}
