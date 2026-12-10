//
//  SpeedAbilityMultiplier.swift
//  pokemon_speed_checker
//

import Foundation

enum SpeedAbilityMultiplier: String, CaseIterable, Identifiable {
    case neutral = "1.0"
    case onePointFive = "1.5"
    case double = "2.0"

    var id: String { rawValue }

    var label: String { "×\(rawValue)" }

    var multiplier: Double {
        switch self {
        case .neutral:
            return 1.0
        case .onePointFive:
            return 1.5
        case .double:
            return 2.0
        }
    }
}
