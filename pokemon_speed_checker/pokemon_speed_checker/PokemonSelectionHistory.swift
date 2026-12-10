//
//  PokemonSelectionHistory.swift
//  pokemon_speed_checker
//

import Foundation

enum PokemonSelectionHistory {
    private static let storageKey = "pokemonSelectionHistory"
    private static let maxCount = 30

    static func load() -> [String] {
        UserDefaults.standard.stringArray(forKey: storageKey) ?? []
    }

    static func add(name: String) {
        var history = load().filter { $0 != name }
        history.insert(name, at: 0)
        if history.count > maxCount {
            history = Array(history.prefix(maxCount))
        }
        UserDefaults.standard.set(history, forKey: storageKey)
    }

    static func pokemons(for names: [String], in list: [PokemonSpeed]) -> [PokemonSpeed] {
        let byName = Dictionary(uniqueKeysWithValues: list.map { ($0.name, $0) })
        return names.compactMap { byName[$0] }
    }
}
