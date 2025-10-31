//
//  ContentView.swift
//  Longevity
//
//  Created by Chris Shireman on 10/23/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var progressMetrics: [ProgressMetrics]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(progressMetrics, id: \.recordedDate) { progressMetric in
                    NavigationLink {
                        VStack {
                            Text(progressMetric.recordedDate.formatted(date: .abbreviated, time: .omitted))
                            if let weight = progressMetric.bodyweight {
                                Text("Weight: \(weight, specifier: "%.1f")")
                            }
                            if let waist = progressMetric.waistCircumference {
                                Text("Waist: \(waist, specifier: "%.1f")")
                            }
                            Spacer()
                        }
                    } label: {
                        Text(progressMetric.recordedDate.formatted(date: .abbreviated, time: .omitted))
                    }
                }
                .onDelete(perform: deleteItems)
            }
#if os(macOS)
            .navigationSplitViewColumnWidth(min: 180, ideal: 200)
#endif
            .toolbar {
#if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
#endif
                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Item", systemImage: "plus")
                    }
                }
            }
        } detail: {
            Text("Select a Progress Metric")
        }
    }

    private func addItem() {
        withAnimation {
            let progressMetric = ProgressMetrics()
            progressMetric.bodyweight = 198.0
            progressMetric.waistCircumference = 39.5
            modelContext.insert(progressMetric)
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(progressMetrics[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: ProgressMetrics.self, inMemory: true)
}
