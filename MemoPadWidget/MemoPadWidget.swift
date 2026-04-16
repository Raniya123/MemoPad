import SwiftUI
import WidgetKit

/// Timeline provider for MemoPad’s widget entry.
struct MemoPadWidget: Widget {
    private enum Constants {
        static let kind = "MemoPadWidget"
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Constants.kind, provider: MemoPadTimelineProvider()) { entry in
            MemoPadWidgetView(family: entry.family, date: entry.date)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("MemoPad")
        .description("Quick access to recording.")
        .supportedFamilies([.accessoryRectangular, .systemSmall])
    }
}

/// Emits a single entry on a 15 minute refresh cadence.
struct MemoPadTimelineProvider: TimelineProvider {
    private enum Constants {
        static let refreshSeconds: TimeInterval = 15 * 60
    }

    func placeholder(in context: Context) -> MemoPadEntry {
        MemoPadEntry(date: Date(), family: context.family)
    }

    func getSnapshot(in context: Context, completion: @escaping (MemoPadEntry) -> Void) {
        completion(MemoPadEntry(date: Date(), family: context.family))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MemoPadEntry>) -> Void) {
        let entry = MemoPadEntry(date: Date(), family: context.family)
        let next = Date().addingTimeInterval(Constants.refreshSeconds)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

/// Widget timeline entry containing the active family for layout switching.
struct MemoPadEntry: TimelineEntry {
    let date: Date
    let family: WidgetFamily
}
