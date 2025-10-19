//
//  DeepWorkWidget.swift
//  DeepWorkWidget
//
//  Created by japsa on 12.01.2025.
//

import WidgetKit
import SwiftUI

@main
struct DeepWorkWidgetBundle: WidgetBundle {
    var body: some Widget {
        DeepWorkWidget()
        if #available(iOS 16.1, *) {
            DeepWorkLiveActivity()
        }
    }
}

struct DeepWorkWidget: Widget {
    let kind: String = "DeepWorkWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            DeepWorkWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Deep Work Widget")
        .description("Track your focus sessions.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), emoji: "🎯", taskName: "Focus Session")
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), emoji: "🎯", taskName: "Focus Session")
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let entries = [SimpleEntry(date: Date(), emoji: "🎯", taskName: "Focus Session")]
        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let emoji: String
    let taskName: String
}

struct DeepWorkWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            Text(entry.emoji)
                .font(.system(size: 40))
            Text(entry.taskName)
                .font(.caption)
        }
    }
}
