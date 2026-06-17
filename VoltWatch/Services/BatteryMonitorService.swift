//
//  BatteryMonitorService.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import UIKit
import Combine

final class BatteryMonitorService: BatteryMonitoring {
    private let levelSubject: CurrentValueSubject<Float, Never>
    private let stateSubject: CurrentValueSubject<UIDevice.BatteryState, Never>
    private var cancellables = Set<AnyCancellable>()

    var levelPublisher: AnyPublisher<Float, Never> {
        levelSubject.eraseToAnyPublisher()
    }

    var statePublisher: AnyPublisher<UIDevice.BatteryState, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    var currentLevel: Float {
        levelSubject.value
    }

    var currentState: UIDevice.BatteryState {
        stateSubject.value
    }

    var isCharging: Bool {
        currentState == .charging
    }

    var stateDescription: String {
        Self.stateString(for: currentState)
    }

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let rawLevel = UIDevice.current.batteryLevel
        let initialLevel = rawLevel >= 0 ? rawLevel : 0.72

        levelSubject = CurrentValueSubject<Float, Never>(initialLevel)
        stateSubject = CurrentValueSubject<UIDevice.BatteryState, Never>(UIDevice.current.batteryState)

        setupObservers()
    }

    private func setupObservers() {
        NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                let newLevel = UIDevice.current.batteryLevel
                if newLevel >= 0 {
                    self?.levelSubject.send(newLevel)
                }
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.stateSubject.send(UIDevice.current.batteryState)
            }
            .store(in: &cancellables)
    }

    static func stateString(for state: UIDevice.BatteryState) -> String {
        switch state {
        case .charging: return "Charging"
        case .full: return "Fully Charged"
        case .unplugged: return "On Battery"
        case .unknown: return "Unknown"
        @unknown default: return "Unknown"
        }
    }
}
