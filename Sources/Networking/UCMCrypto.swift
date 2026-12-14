// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation

/// AES-256-CBC + PKCS7 解密，密钥 32 字节，IV 取密钥前 16 字节。
func ucmDecryptAESCBC(_ cipherUCMValue: Data, key keyUCMValue: Data, iv ivUCMValue: Data) -> String? {
    guard keyUCMValue.count == kCCKeySizeAES256, ivUCMValue.count == kCCBlockSizeAES128 else { return nil }
    let bufferSizeUCMValue = cipherUCMValue.count + kCCBlockSizeAES128
    var bufferUCMValue = Data(count: bufferSizeUCMValue)
    var decryptedSizeUCMValue = 0
    let statusUCMValue = bufferUCMValue.withUnsafeMutableBytes { bufferBytesUCMValue in
        cipherUCMValue.withUnsafeBytes { cipherBytesUCMValue in
            keyUCMValue.withUnsafeBytes { keyBytesUCMValue in
                ivUCMValue.withUnsafeBytes { ivBytesUCMValue in
                    CCCrypt(
                        CCOperation(kCCDecrypt),
                        CCAlgorithm(kCCAlgorithmAES),
                        CCOptions(kCCOptionPKCS7Padding),
                        keyBytesUCMValue.baseAddress,
                        keyUCMValue.count,
                        ivBytesUCMValue.baseAddress,
                        cipherBytesUCMValue.baseAddress,
                        cipherUCMValue.count,
                        bufferBytesUCMValue.baseAddress,
                        bufferSizeUCMValue,
                        &decryptedSizeUCMValue
                    )
                }
            }
        }
    }
    guard statusUCMValue == kCCSuccess else { return nil }
    bufferUCMValue.count = decryptedSizeUCMValue
    return String(data: bufferUCMValue, encoding: .utf8)
}
