//
//  PokemonNature.swift
//  pokemon_speed_checker
//

import Foundation

enum SpeedNatureMultiplier: String, CaseIterable, Identifiable {
    case down = "0.9"
    case neutral = "1.0"
    case up = "1.1"

    var id: String { rawValue }

    var label: String { "×\(rawValue)" }

    var multiplier: Double {
        switch self {
        case .down:
            return 0.9
        case .neutral:
            return 1.0
        case .up:
            return 1.1
        }
    }

    func actualSpeed(for pokemon: PokemonSpeed) -> Int {
        switch self {
        case .up:
            return pokemon.speedMax
        case .neutral:
            return pokemon.speedSemi
        case .down:
            return pokemon.speedMin
        }
    }
}
