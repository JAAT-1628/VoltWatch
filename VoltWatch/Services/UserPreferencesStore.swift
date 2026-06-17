//
//  UserPreferencesStore.swift
//  VoltWatch
//
//  Created by Riptik Jhajhria on 17/06/26.
//

import Foundation

final class UserPreferencesStore: UserPreferences {
    private let defaults = UserDefaults.standard
    private let targetKey = "targetAlertPercentage"

    var targetAlertPercentage: Int? {
        get { defaults.object(forKey: targetKey) as? Int }
        set {
            if let value = newValue {
                defaults.set(value, forKey: targetKey)
            } else {
                defaults.removeObject(forKey: targetKey)
            }
        }
    }
}
