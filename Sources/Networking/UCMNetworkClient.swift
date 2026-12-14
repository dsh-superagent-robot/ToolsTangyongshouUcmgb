// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation
import CryptoKit
import UIKit

enum UCMServiceConfiguration {
    /// 自有服务主机：取自项目信息.json 的 app.ip（本次固定值），不使用示例地址。
    static let hostUCMValue = "8.222.141.172"

    static var bundleIdentifierUCMValue: String {
        Bundle.main.bundleIdentifier ?? "com.scanner.merge.drift"
    }

    static var versionUCMValue: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0.0"
    }

    static var systemVersionUCMValue: String {
        "iOS \(UIDevice.current.systemVersion)"
    }

    static var localeUCMValue: String {
        Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
    }

    static var deviceGUIDUCMValue: String {
        let keyUCMValue = "ucm.device.guid"
        if let savedUCMValue = UserDefaults.standard.string(forKey: keyUCMValue), !savedUCMValue.isEmpty {
            return savedUCMValue
        }
        let guidUCMValue = UUID().uuidString
        UserDefaults.standard.set(guidUCMValue, forKey: keyUCMValue)
        return guidUCMValue
    }

    static func urlUCMValue(portUCMValue: Int, pathUCMValue: String) -> URL? {
        var componentsUCMValue = URLComponents()
        componentsUCMValue.scheme = "http"
        componentsUCMValue.host = hostUCMValue
        componentsUCMValue.port = portUCMValue
        componentsUCMValue.path = pathUCMValue
        return componentsUCMValue.url
    }

    static func md5UCMValue(_ textUCMValue: String) -> String {
        let digestUCMValue = Insecure.MD5.hash(data: Data(textUCMValue.utf8))
        return digestUCMValue.map { String(format: "%02x", $0) }.joined()
    }
}

struct UCMNetworkClient: Sendable {
    let sessionUCMValue: URLSession

    init(sessionUCMValue: URLSession = .shared) {
        self.sessionUCMValue = sessionUCMValue
    }

    func ucmPostJSON(_ urlUCMValue: URL, bodyUCMValue: [String: Any], timeoutUCMValue: TimeInterval = 30) async throws -> (Data, HTTPURLResponse) {
        var requestUCMValue = URLRequest(url: urlUCMValue)
        requestUCMValue.httpMethod = "POST"
        requestUCMValue.timeoutInterval = timeoutUCMValue
        requestUCMValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestUCMValue.httpBody = try JSONSerialization.data(withJSONObject: bodyUCMValue)
        return try await ucmPerform(requestUCMValue)
    }

    func ucmPostRaw(_ urlUCMValue: URL, bodyUCMValue: Data, contentTypeUCMValue: String = "application/json", timeoutUCMValue: TimeInterval = 60) async throws -> (Data, HTTPURLResponse) {
        var requestUCMValue = URLRequest(url: urlUCMValue)
        requestUCMValue.httpMethod = "POST"
        requestUCMValue.timeoutInterval = timeoutUCMValue
        requestUCMValue.setValue(contentTypeUCMValue, forHTTPHeaderField: "Content-Type")
        requestUCMValue.httpBody = bodyUCMValue
        return try await ucmPerform(requestUCMValue)
    }

    func ucmGet(_ urlUCMValue: URL, timeoutUCMValue: TimeInterval = 30) async throws -> (Data, HTTPURLResponse) {
        var requestUCMValue = URLRequest(url: urlUCMValue)
        requestUCMValue.httpMethod = "GET"
        requestUCMValue.timeoutInterval = timeoutUCMValue
        return try await ucmPerform(requestUCMValue)
    }

    func ucmPerform(_ requestUCMValue: URLRequest) async throws -> (Data, HTTPURLResponse) {
        do {
            let (dataUCMValue, responseUCMValue) = try await sessionUCMValue.data(for: requestUCMValue)
            guard let httpUCMValue = responseUCMValue as? HTTPURLResponse else {
                throw AppUCMError.networkUCMUnavailable
            }
            return (dataUCMValue, httpUCMValue)
        } catch let errorUCMValue as AppUCMError {
            throw errorUCMValue
        } catch {
            throw AppUCMError.networkUCMUnavailable
        }
    }

    func ucmMultipart(
        _ urlUCMValue: URL,
        fieldsUCMValue: [String: String],
        fileFieldUCMValue: String,
        fileNameUCMValue: String,
        mimeTypeUCMValue: String,
        fileDataUCMValue: Data,
        timeoutUCMValue: TimeInterval = 60
    ) async throws -> Data {
        let boundaryUCMValue = "----UCMFormBoundary\(UUID().uuidString)"
        var bodyUCMValue = Data()
        for (keyUCMValue, valueUCMValue) in fieldsUCMValue {
            bodyUCMValue.append("--\(boundaryUCMValue)\r\n".data(using: .utf8)!)
            bodyUCMValue.append("Content-Disposition: form-data; name=\"\(keyUCMValue)\"\r\n\r\n".data(using: .utf8)!)
            bodyUCMValue.append("\(valueUCMValue)\r\n".data(using: .utf8)!)
        }
        bodyUCMValue.append("--\(boundaryUCMValue)\r\n".data(using: .utf8)!)
        bodyUCMValue.append("Content-Disposition: form-data; name=\"\(fileFieldUCMValue)\"; filename=\"\(fileNameUCMValue)\"\r\n".data(using: .utf8)!)
        bodyUCMValue.append("Content-Type: \(mimeTypeUCMValue)\r\n\r\n".data(using: .utf8)!)
        bodyUCMValue.append(fileDataUCMValue)
        bodyUCMValue.append("\r\n--\(boundaryUCMValue)--\r\n".data(using: .utf8)!)
        var requestUCMValue = URLRequest(url: urlUCMValue)
        requestUCMValue.httpMethod = "POST"
        requestUCMValue.timeoutInterval = timeoutUCMValue
        requestUCMValue.setValue("multipart/form-data; boundary=\(boundaryUCMValue)", forHTTPHeaderField: "Content-Type")
        requestUCMValue.httpBody = bodyUCMValue
        let (dataUCMValue, httpUCMValue) = try await ucmPerform(requestUCMValue)
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("服务返回异常（\(httpUCMValue.statusCode)）")
        }
        return dataUCMValue
    }
}

enum UCMAESDecryptor {
    /// 服务端返回 32 字节 ASCII 密钥前缀 + Base64(AES-256-CBC/PKCS7 密文)。
    static func decryptUCMValue(_ rawUCMValue: String) -> String? {
        let dataUCMValue = Data(rawUCMValue.utf8)
        guard dataUCMValue.count > 32 else { return nil }
        let keyUCMValue = dataUCMValue.prefix(32)
        let ivUCMValue = keyUCMValue.prefix(16)
        let cipherBase64UCMValue = String(decoding: dataUCMValue.dropFirst(32), as: UTF8.self)
        guard let cipherUCMValue = Data(base64Encoded: cipherBase64UCMValue, options: [.ignoreUnknownCharacters]) else {
            return nil
        }
        return ucmAES128CBCDecrypt(cipherUCMValue, keyUCMValue: Data(keyUCMValue), ivUCMValue: Data(ivUCMValue))
    }

    /// 使用 CommonCrypto 进行 AES-256-CBC 解密（密钥 32 字节，IV 16 字节）。
    static func ucmAES128CBCDecrypt(_ cipherUCMValue: Data, keyUCMValue: Data, ivUCMValue: Data) -> String? {
        ucmDecryptAESCBC(cipherUCMValue, key: keyUCMValue, iv: ivUCMValue)
    }
}
