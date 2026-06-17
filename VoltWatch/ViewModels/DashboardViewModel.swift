//
//  DashboardViewModel.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import SwiftUI
import Combine

@Observable
@MainActor
final class DashboardViewModel {
    private let batteryMonitor: BatteryMonitoring
    private let notificationProvider: NotificationProviding
    private let hapticProvider: HapticProviding
    private var preferencesStore: UserPreferences
    private let batteryRepository: BatteryLogging

    var currentLevel: Float = 0
    var currentStateDescription: String = ""
    var isCharging: Bool = false
    var estimatedTimeString: String?

    private var chargingStartTime: Date?
    private var chargingStartLevel: Float?
    private var estimatedTimeToFull: TimeInterval?

    private var lastLogTime: Date?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    init(
        batteryMonitor: BatteryMonitoring,
        notificationProvider: NotificationProviding,
        hapticProvider: HapticProviding,
        preferencesStore: UserPreferences,
        batteryRepository: BatteryLogging
    ) {
        self.batteryMonitor = batteryMonitor
        self.notificationProvider = notificationProvider
        self.hapticProvider = hapticProvider
        self.preferencesStore = preferencesStore
        self.batteryRepository = batteryRepository

        self.currentLevel = batteryMonitor.currentLevel
        self.currentStateDescription = batteryMonitor.stateDescription
        self.isCharging = batteryMonitor.isCharging

        setupSubscriptions()
        logCurrentBatteryLevel()
    }

    func requestNotificationPermission() async {
        _ = await notificationProvider.requestAuthorization()
    }

    private func setupSubscriptions() {
        batteryMonitor.levelPublisher
            .sink { [weak self] newLevel in
                guard let self else { return }
                self.currentLevel = newLevel
                self.checkAlertThreshold(level: newLevel)
                self.updateChargingEstimate()
                self.periodicLog()
            }
            .store(in: &cancellables)

        batteryMonitor.statePublisher
            .sink { [weak self] newState in
                guard let self else { return }
                self.isCharging = (newState == .charging)
                self.currentStateDescription = BatteryMonitorService.stateString(for: newState)

                if newState == .charging {
                    self.chargingStartTime = Date()
                    self.chargingStartLevel = self.currentLevel
                    self.hapticProvider.triggerPlugInFeedback()
                } else {
                    self.chargingStartTime = nil
                    self.chargingStartLevel = nil
                    self.estimatedTimeToFull = nil
                    self.estimatedTimeString = nil
                }
            }
            .store(in: &cancellables)
    }

    private func checkAlertThreshold(level: Float) {
        guard let target = preferencesStore.targetAlertPercentage else { return }
        let currentPercentage = Int(round(level * 100))
        if currentPercentage == target {
            notificationProvider.sendBatteryAlert(percentage: target)
            hapticProvider.triggerSuccessFeedback()
        }
    }

    private func updateChargingEstimate() {
        guard isCharging,
              let startTime = chargingStartTime,
              let startLevel = chargingStartLevel else {
            estimatedTimeToFull = nil
            estimatedTimeString = nil
            return
        }

        let levelDelta = currentLevel - startLevel
        let elapsed = Date().timeIntervalSince(startTime)

        guard levelDelta > 0.005, elapsed > 30 else {
            return
        }

        let remaining = 1.0 - Double(currentLevel)
        let rate = Double(levelDelta) / elapsed
        estimatedTimeToFull = remaining / rate

        formatEstimatedTime()
    }

    private func formatEstimatedTime() {
        guard let time = estimatedTimeToFull, time.isFinite, time > 0 else {
            estimatedTimeString = nil
            return
        }
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        if hours > 0 {
            estimatedTimeString = "\(hours)h \(minutes)m"
        } else {
            estimatedTimeString = "\(minutes)m"
        }
    }

    private func periodicLog() {
        let interval: TimeInterval = 15 * 60
        if let last = lastLogTime, Date().timeIntervalSince(last) < interval {
            return
        }
        logCurrentBatteryLevel()
    }

    private func logCurrentBatteryLevel() {
        batteryRepository.logBatteryLevel(level: currentLevel, stateDescription: currentStateDescription)
        lastLogTime = Date()
    }
}
