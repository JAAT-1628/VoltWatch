//
//  HistoryViewModel.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import SwiftUI

@Observable
@MainActor
final class HistoryViewModel {
    private let batteryRepository: BatteryLogging

    private(set) var records: [BatteryRecord] = []
    var selectedTimeRange: TimeRange = .day {
        didSet {
            fetchRecords()
        }
    }

    enum TimeRange: String, CaseIterable, Identifiable {
        case hour = "1H"
        case day = "24H"
        case week = "7D"
        case all = "All"

        var id: String { rawValue }

        var dateThreshold: Date? {
            let calendar = Calendar.current
            switch self {
            case .hour:  return calendar.date(byAdding: .hour, value: -1, to: .now)
            case .day:   return calendar.date(byAdding: .day, value: -1, to: .now)
            case .week:  return calendar.date(byAdding: .day, value: -7, to: .now)
            case .all:   return nil
            }
        }
    }

    init(batteryRepository: BatteryLogging) {
        self.batteryRepository = batteryRepository
    }

    func fetchRecords() {
        records = batteryRepository.fetchRecords(since: selectedTimeRange.dateThreshold)
    }

    func clearAllRecords() {
        batteryRepository.clearAllRecords()
        records = []
    }

    var chartRecords: [BatteryRecord] {
        records.reversed()
    }

    var averageLevel: Float {
        guard !records.isEmpty else { return 0 }
        return records.reduce(Float(0)) { $0 + $1.level } / Float(records.count)
    }

    var minLevel: Float {
        records.map(\.level).min() ?? 0
    }

    var maxLevel: Float {
        records.map(\.level).max() ?? 0
    }
}
