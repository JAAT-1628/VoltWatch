//
//  ViewModelFactory.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26.
//

import Foundation

@MainActor
final class ViewModelFactory {
    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
    }

    func makeDashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(
            batteryMonitor: container.batteryMonitor,
            notificationProvider: container.notificationProvider,
            hapticProvider: container.hapticProvider,
            preferencesStore: container.preferencesStore,
            batteryRepository: container.batteryRepository
        )
    }

    func makeHistoryViewModel() -> HistoryViewModel {
        HistoryViewModel(batteryRepository: container.batteryRepository)
    }

    func makeAlertViewModel() -> AlertViewModel {
        AlertViewModel(
            preferencesStore: container.preferencesStore,
            notificationProvider: container.notificationProvider
        )
    }
}
