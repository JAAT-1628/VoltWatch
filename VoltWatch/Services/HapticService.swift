//
//  HapticService.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26
//

import UIKit

final class HapticService: HapticProviding {
    func triggerPlugInFeedback() {
        let heavy = UIImpactFeedbackGenerator(style: .heavy)
        heavy.prepare()
        heavy.impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            let light = UIImpactFeedbackGenerator(style: .light)
            light.impactOccurred()
        }
    }

    func triggerSuccessFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
}
