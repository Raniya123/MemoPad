import AppIntents
import SwiftUI
import WidgetKit

/// SwiftUI layouts for MemoPad widget families.
struct MemoPadWidgetView: View {
    private enum Constants {
        static let appName = "MemoPad"
        static let tapToRecord = "Tap to record"
        static let noRecording = "No recordings yet"
    }

    let family: WidgetFamily
    let date: Date

    var body: some View {
        content
            .id(date)
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryRectangular:
            accessoryRectangular
        case .systemSmall:
            systemSmall
        default:
            systemSmall
        }
    }

    private var accessoryRectangular: some View {
        HStack {
            Image(systemName: "mic.fill")
            VStack(alignment: .leading) {
                Text(Constants.tapToRecord)
                Button(intent: StartRecordingIntent()) {
                    Text(Constants.tapToRecord)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var systemSmall: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "mic.fill")
                .font(.system(size: 28, weight: .semibold))

            Text(Constants.appName)
                .font(.headline)

            Text(lastRecordedLabel)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding()
    }

    private var lastRecordedLabel: String {
        guard let last = SharedStore.lastRecordedAt() else { return Constants.noRecording }
        return last.formatted(.relative(presentation: .numeric, unitsStyle: .wide))
    }
}
