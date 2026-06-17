//
//  BatteryLogRepository.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26.
//

import SwiftData
import Foundation

@MainActor
final class BatteryLogRepository: BatteryLogging {
    private let context: ModelContext

    init(modelContainer: ModelContainer) {
        self.context = modelContainer.mainContext
    }

    func logBatteryLevel(level: Float, stateDescription: String) {
        let record = BatteryRecord(level: level >= 0 ? level : 0, state: stateDescription)
        context.insert(record)
        try? context.save()
    }

    func fetchRecords(since date: Date?) -> [BatteryRecord] {
        var descriptor = FetchDescriptor<BatteryRecord>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )

        if let date = date {
            descriptor.predicate = #Predicate<BatteryRecord> { record in
                record.timestamp >= date
            }
        }

        return (try? context.fetch(descriptor)) ?? []
    }

    func clearAllRecords() {
        do {
            try context.delete(model: BatteryRecord.self)
            try context.save()
        } catch {}
    }
}
