//
//  BatteryRecord.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import SwiftData
import Foundation

@Model
final class BatteryRecord {
    var id: UUID
    var timestamp: Date
    var level: Float
    var state: String

    init(id: UUID = UUID(), timestamp: Date = .now, level: Float, state: String) {
        self.id = id
        self.timestamp = timestamp
        self.level = level
        self.state = state
    }
}
