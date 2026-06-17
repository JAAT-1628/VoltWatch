//
//  AppContainer.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26.
//

import SwiftData
import Foundation

@MainActor
final class AppContainer {
    let modelContainer: ModelContainer
    let batteryMonitor: BatteryMonitoring
    let notificationProvider: NotificationProviding
    let hapticProvider: HapticProviding
    let preferencesStore: UserPreferences
    let batteryRepository: BatteryLogging
    let backgroundTaskProvider: BackgroundTaskService

    init() {
        do {
            modelContainer = try ModelContainer(for: BatteryRecord.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }

        batteryMonitor = BatteryMonitorService()
        notificationProvider = NotificationService()
        hapticProvider = HapticService()
        preferencesStore = UserPreferencesStore()
        batteryRepository = BatteryLogRepository(modelContainer: modelContainer)
        backgroundTaskProvider = BackgroundTaskService(repository: batteryRepository)
    }
}
