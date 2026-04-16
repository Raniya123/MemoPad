import SwiftUI

/// SwiftUI surface for MemoPad encryption; contains no business logic.
struct EncryptionView: View {
    private enum Constants {
        static let title = "MemoPad"
        static let inputPlaceholder = "Type text…"
        static let encryptTitle = "Encrypt"
        static let decryptTitle = "Decrypt"
        static let resultHeading = "Result"
    }

    @StateObject private var viewModel: EncryptionViewModel
    @State private var inputText: String = ""

    /// Creates the screen with a newly constructed `@StateObject` view model using injected crypto services.
    init(cryptoService: CryptoServiceProtocol) {
        _viewModel = StateObject(wrappedValue: EncryptionViewModel(cryptoService: cryptoService))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(Constants.inputPlaceholder, text: $inputText, axis: .vertical)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section {
                    HStack {
                        Button(Constants.encryptTitle) {
                            Task { await viewModel.encrypt(input: inputText) }
                        }

                        Button(Constants.decryptTitle) {
                            Task { await viewModel.decrypt(input: inputText) }
                        }
                    }
                }

                Section(Constants.resultHeading) {
                    switch viewModel.state {
                    case .idle:
                        Text("")
                            .accessibilityHidden(true)
                    case .encrypting:
                        ProgressView()
                    case .success(let value):
                        Text(value)
                            .textSelection(.enabled)
                    case .failure(let error):
                        Text(error.localizedDescription)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(Constants.title)
        }
    }
}
