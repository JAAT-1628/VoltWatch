//
//  AlertViewModel.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import SwiftUI

@Observable
@MainActor
final class AlertViewModel {
    private var preferencesStore: UserPreferences
    private let notificationProvider: NotificationProviding

    var inputText: String = ""
    var isAlertActive: Bool = false
    var currentTarget: Int?
    var showInvalidInput: Bool = false
    var showSavedConfirmation: Bool = false

    init(preferencesStore: UserPreferences, notificationProvider: NotificationProviding) {
        self.preferencesStore = preferencesStore
        self.notificationProvider = notificationProvider
    }

    func loadCurrentTarget() {
        if let saved = preferencesStore.targetAlertPercentage {
            currentTarget = saved
            isAlertActive = true
            inputText = "\(saved)"
        }
    }

    func saveTarget() {
        let trimmed = inputText.trimmingCharacters(in: .whitespaces)
        guard let value = Int(trimmed), value >= 1, value <= 100 else {
            showInvalidInput = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.showInvalidInput = false
            }
            return
        }

        currentTarget = value
        isAlertActive = true
        preferencesStore.targetAlertPercentage = value
        showSavedConfirmation = true

        Task {
            if !notificationProvider.isAuthorized {
                _ = await notificationProvider.requestAuthorization()
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showSavedConfirmation = false
        }
    }

    func clearTarget() {
        currentTarget = nil
        isAlertActive = false
        inputText = ""
        preferencesStore.targetAlertPercentage = nil
    }
}
