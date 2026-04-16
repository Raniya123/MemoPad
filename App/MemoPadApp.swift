import SwiftUI

@main
struct MemoPadApp: App {
    var body: some Scene {
        WindowGroup {
            MemoPadRootView()
        }
    }
}

/// Hosts the main encryption UI and coordinates deep links with the widget extension.
private struct MemoPadRootView: View {
    private enum Constants {
        static let scheme = "memopad"
        static let recordHost = "record"
    }

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        EncryptionView(cryptoService: CryptoService())
            .onOpenURL { url in
                handle(url: url)
            }
            .onAppear {
                consumeWidgetHandoffIfNeeded()
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active else { return }
                consumeWidgetHandoffIfNeeded()
            }
    }

    /// Handles deep links and keeps widget-visible state in sync.
    private func handle(url: URL) {
        guard url.scheme == Constants.scheme, url.host == Constants.recordHost else { return }
        SharedStore.setLastRecordedAt(Date())
    }

    /// Applies the same behavior as the URL scheme when launched from the widget intent handoff.
    private func consumeWidgetHandoffIfNeeded() {
        guard SharedStore.consumePendingRecordDeepLink() else { return }
        SharedStore.setLastRecordedAt(Date())
    }
}
