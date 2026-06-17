//
//  NotificationService.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import UserNotifications

final class NotificationService: NotificationProviding {
    var isAuthorized: Bool = false

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            return granted
        } catch {
            return false
        }
    }

    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    func sendBatteryAlert(percentage: Int) {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "⚡ VoltWatch Alert"
        content.body = "Battery has reached your target of \(percentage)%"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "batteryAlert-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
