import AppIntents
import Foundation

#if canImport(UIKit) && !WIDGET_EXTENSION
import UIKit
#endif

/// Starts recording by opening the app via the MemoPad URL scheme (app) or App Group handoff (widget).
///
/// Widget extensions cannot use `UIApplication.shared`, so the widget path stores a pending flag in
/// `SharedStore` and relies on `openAppWhenRun` to foreground the app, where the same deep-link
/// handling runs as for `memopad://record`.
struct StartRecordingIntent: AppIntent {
    private enum Constants {
        static let recordURLString = "memopad://record"
    }

    static var title: LocalizedStringResource { "Start Recording" }

    /// Ensures the host app is brought forward when the intent runs from interactive widgets.
    static var openAppWhenRun: Bool { true }

    /// Opens the recording deep link, using UIApplication on the app target and App Group handoff on extensions.
    @MainActor
    func perform() async throws -> some IntentResult {
        #if WIDGET_EXTENSION
        SharedStore.setPendingRecordDeepLink(true)
        return .result()
        #else
        guard let url = URL(string: Constants.recordURLString) else {
            return .result()
        }

        #if canImport(UIKit)
        let opened = await UIApplication.shared.open(url)
        guard opened else {
            return .result()
        }
        #endif

        return .result()
        #endif
    }
}
