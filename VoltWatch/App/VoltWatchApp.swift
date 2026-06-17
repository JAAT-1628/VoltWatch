//
//  VoltWatchApp.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 16/06/26
//

import SwiftUI
import SwiftData

@main
struct VoltWatchApp: App {
    @MainActor let container: AppContainer
    @MainActor let factory: ViewModelFactory

    init() {
        let appContainer = AppContainer()
        self.container = appContainer
        self.factory = ViewModelFactory(container: appContainer)
    }

    var body: some Scene {
        WindowGroup {
            ContentView(factory: factory)
                .onAppear {
                    container.backgroundTaskProvider.registerTasks()
                    container.backgroundTaskProvider.scheduleNextBatteryLog()

                    Task {
                        await container.notificationProvider.checkAuthorizationStatus()
                    }
                }
        }
        .modelContainer(container.modelContainer)
    }
}
