//
//  BatteryMonitoring.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26.
//

import Foundation
import Combine
import UIKit

protocol BatteryMonitoring {
    var levelPublisher: AnyPublisher<Float, Never> { get }
    var statePublisher: AnyPublisher<UIDevice.BatteryState, Never> { get }
    var currentLevel: Float { get }
    var currentState: UIDevice.BatteryState { get }
    var isCharging: Bool { get }
    var stateDescription: String { get }
}

protocol NotificationProviding {
    var isAuthorized: Bool { get }
    func requestAuthorization() async -> Bool
    func checkAuthorizationStatus() async
    func sendBatteryAlert(percentage: Int)
}

protocol HapticProviding {
    func triggerPlugInFeedback()
    func triggerSuccessFeedback()
}

protocol BatteryLogging {
    func logBatteryLevel(level: Float, stateDescription: String)
    func fetchRecords(since date: Date?) -> [BatteryRecord]
    func clearAllRecords()
}

protocol UserPreferences {
    var targetAlertPercentage: Int? { get set }
}
