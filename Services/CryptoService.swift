import CryptoKit
import Foundation
import Security

/// Errors thrown by MemoPad cryptography and Keychain access.
enum CryptoError: LocalizedError {
    case emptyInput
    case invalidCombinedCiphertext
    case encryptionFailed
    case decryptionFailed
    case keyGenerationFailed
    case keychainUnexpectedStatus(OSStatus)
    case keychainItemNotFound
    case keychainDuplicateItem

    var errorDescription: String? {
        switch self {
        case .emptyInput:
            return "Input cannot be empty."
        case .invalidCombinedCiphertext:
            return "The encrypted payload is invalid or corrupted."
        case .encryptionFailed:
            return "Encryption failed."
        case .decryptionFailed:
            return "Decryption failed."
        case .keyGenerationFailed:
            return "Failed to generate a secure encryption key."
        case .keychainUnexpectedStatus(let status):
            return "Keychain error (code \(Int(status)))."
        case .keychainItemNotFound:
            return "Encryption key not found in Keychain."
        case .keychainDuplicateItem:
            return "Encryption key already exists in Keychain."
        }
    }
}

/// Abstraction for testable AES-GCM encryption.
protocol CryptoServiceProtocol {
    /// Encrypts UTF-8 plaintext using AES-GCM and returns a Base64 combined blob (nonce + ciphertext + tag).
    func encrypt(_ plaintext: String) async throws -> String

    /// Decrypts a Base64 combined blob produced by `encrypt` back into UTF-8 plaintext.
    func decrypt(_ ciphertext: String) async throws -> String
}

/// Production AES-GCM service backed by a device-only Keychain symmetric key.
struct CryptoService: CryptoServiceProtocol {
    private enum Constants {
        static let keychainService = "com.memopad.crypto.key"
        static let keychainAccount = "MemoPad.AES256.symmetricKey"
    }

    /// Encrypts plaintext using AES-GCM with a persisted 256-bit symmetric key.
    func encrypt(_ plaintext: String) async throws -> String {
        let trimmed = plaintext.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CryptoError.emptyInput }

        return try await Task {
            let key = try loadOrCreateKey()
            let data = Data(trimmed.utf8)
            let sealed = try AES.GCM.seal(data, using: key)
            guard let combined = sealed.combined else { throw CryptoError.encryptionFailed }
            return combined.base64EncodedString()
        }.value
    }

    /// Decrypts a Base64 combined blob produced by `encrypt`.
    func decrypt(_ ciphertext: String) async throws -> String {
        let trimmed = ciphertext.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CryptoError.emptyInput }

        return try await Task {
            let key = try loadOrCreateKey()
            guard let data = Data(base64Encoded: trimmed) else { throw CryptoError.invalidCombinedCiphertext }
            let box = try AES.GCM.SealedBox(combined: data)
            let decrypted = try AES.GCM.open(box, using: key)
            guard let text = String(data: decrypted, encoding: .utf8) else { throw CryptoError.decryptionFailed }
            return text
        }.value
    }

    /// Loads an existing AES key from Keychain or creates and stores a new 256-bit key on first launch.
    private func loadOrCreateKey() throws -> SymmetricKey {
        if let data = try loadKeyData() {
            return SymmetricKey(data: data)
        }

        let key = SymmetricKey(size: .bits256)
        let data = key.withUnsafeBytes { Data($0) }
        do {
            try storeKeyData(data)
            return key
        } catch CryptoError.keychainDuplicateItem {
            let data = try loadKeyData()
            guard let data else { throw CryptoError.keychainItemNotFound }
            return SymmetricKey(data: data)
        }
    }

    /// Reads symmetric key material from Keychain.
    private func loadKeyData() throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Constants.keychainService,
            kSecAttrAccount as String: Constants.keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw CryptoError.keychainUnexpectedStatus(status) }
        guard let data = item as? Data else { throw CryptoError.keychainUnexpectedStatus(status) }
        return data
    }

    /// Persists symmetric key material using a generic password item with device-only accessibility.
    private func storeKeyData(_ data: Data) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Constants.keychainService,
            kSecAttrAccount as String: Constants.keychainAccount,
            kSecValueData as String: data,
            // Avoid iCloud backup and keep key available only while unlocked on this device.
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecDuplicateItem { throw CryptoError.keychainDuplicateItem }
        guard status == errSecSuccess else { throw CryptoError.keychainUnexpectedStatus(status) }
    }
}

/// Deterministic mock used by previews and unit tests (not AES-GCM).
struct MockCryptoService: CryptoServiceProtocol {
    private enum Constants {
        static let prefix = "memopad.mock."
    }

    /// Encodes plaintext with a reversible mock format for fast tests.
    func encrypt(_ plaintext: String) async throws -> String {
        let trimmed = plaintext.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CryptoError.emptyInput }
        return Constants.prefix + Data(trimmed.utf8).base64EncodedString()
    }

    /// Decodes mock ciphertext produced by `encrypt`.
    func decrypt(_ ciphertext: String) async throws -> String {
        let trimmed = ciphertext.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CryptoError.emptyInput }
        guard trimmed.hasPrefix(Constants.prefix) else { throw CryptoError.invalidCombinedCiphertext }
        let b64 = String(trimmed.dropFirst(Constants.prefix.count))
        guard let data = Data(base64Encoded: b64), let text = String(data: data, encoding: .utf8) else {
            throw CryptoError.invalidCombinedCiphertext
        }
        return text
    }
}
