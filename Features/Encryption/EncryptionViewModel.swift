import Foundation

/// High-level encryption UI state for the MemoPad screen.
enum EncryptionState: Equatable {
    case idle
    /// Busy state used for both encrypt and decrypt operations.
    case encrypting
    case success(String)
    case failure(Error)

    static func == (lhs: EncryptionState, rhs: EncryptionState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle):
            return true
        case (.encrypting, .encrypting):
            return true
        case let (.success(a), .success(b)):
            return a == b
        case let (.failure(l), .failure(r)):
            return l.localizedDescription == r.localizedDescription
        default:
            return false
        }
    }
}

/// Orchestrates encryption/decryption while keeping UI state on the main actor.
@MainActor
final class EncryptionViewModel: ObservableObject {
    @Published private(set) var state: EncryptionState = .idle

    private let cryptoService: CryptoServiceProtocol

    /// Creates a view model with an injectable crypto service for testability.
    init(cryptoService: CryptoServiceProtocol) {
        self.cryptoService = cryptoService
    }

    /// Encrypts the provided input and publishes progress via `state`.
    func encrypt(input: String) async {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            state = .failure(CryptoError.emptyInput)
            return
        }

        state = .encrypting
        do {
            let output = try await cryptoService.encrypt(trimmed)
            state = .success(output)
        } catch let error as CryptoError {
            state = .failure(error)
        } catch {
            state = .failure(error)
        }
    }

    /// Decrypts the provided ciphertext and publishes progress via `state`.
    func decrypt(input: String) async {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            state = .failure(CryptoError.emptyInput)
            return
        }

        state = .encrypting
        do {
            let output = try await cryptoService.decrypt(trimmed)
            state = .success(output)
        } catch let error as CryptoError {
            state = .failure(error)
        } catch {
            state = .failure(error)
        }
    }
}
