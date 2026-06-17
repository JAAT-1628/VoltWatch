//
//  BackgroundTaskService.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import BackgroundTasks
import UIKit

final class BackgroundTaskService {
    static let batteryLogTaskIdentifier = "com.voltwatch.batterylog"
    private let repository: BatteryLogging

    init(repository: BatteryLogging) {
        self.repository = repository
    }

    func registerTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.batteryLogTaskIdentifier,
            using: .main
        ) { [weak self] task in
            guard let self, let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            self.handleBatteryLogTask(refreshTask)
        }
    }

    func scheduleNextBatteryLog() {
        let request = BGAppRefreshTaskRequest(identifier: Self.batteryLogTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }

    private func handleBatteryLogTask(_ task: BGAppRefreshTask) {
        scheduleNextBatteryLog()

        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }

        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        let stateString = BatteryMonitorService.stateString(for: UIDevice.current.batteryState)

        repository.logBatteryLevel(level: level, stateDescription: stateString)
        task.setTaskCompleted(success: true)
    }
}
