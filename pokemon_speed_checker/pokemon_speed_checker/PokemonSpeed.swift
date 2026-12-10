//
//  PokemonSpeed.swift
//  pokemon_speed_checker
//

import Foundation
import SwiftUI
import UIKit

struct PokemonSpeed: Identifiable {
    let id: Int
    let name: String
    let imageURL: String
    let speedBase: Int
    let speedMax: Int
    let speedSemi: Int
    let speedNeutral: Int
    let speedMin: Int
    let speedMinNoNature: Int
}

enum PokemonImageLoader {
    static func url(for imagePath: String) -> URL? {
        let nsPath = imagePath as NSString
        let directory = nsPath.deletingLastPathComponent
        let file = nsPath.lastPathComponent as NSString
        let name = file.deletingPathExtension
        let ext = file.pathExtension
        guard !name.isEmpty, !ext.isEmpty else { return nil }

        let nameCandidates = unicodeNormalizedCandidates(name)
        for candidate in nameCandidates {
            if !directory.isEmpty && directory != "." {
                if let url = Bundle.main.url(forResource: candidate, withExtension: ext, subdirectory: directory) {
                    return url
                }
            }
            if let url = Bundle.main.url(forResource: candidate, withExtension: ext) {
                return url
            }
        }
        return nil
    }

    private static func unicodeNormalizedCandidates(_ string: String) -> [String] {
        let nfc = string.precomposedStringWithCanonicalMapping
        let nfd = string.decomposedStringWithCanonicalMapping
        if nfc == nfd { return [string] }
        return Array(Set([string, nfc, nfd]))
    }
}

struct PokemonIconView: View {
    let imagePath: String

    var body: some View {
        Group {
            if let url = PokemonImageLoader.url(for: imagePath),
               let data = try? Data(contentsOf: url),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.gray.opacity(0.2)
            }
        }
    }
}

enum PokemonSpeedLoader {
    private static func toKatakana(_ string: String) -> String {
        string.applyingTransform(StringTransform.hiraganaToKatakana, reverse: false) ?? string
    }

    static func search(query: String, in list: [PokemonSpeed]) -> [PokemonSpeed] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let normalizedQuery = toKatakana(trimmed)

        return list.filter { pokemon in
            let normalizedName = toKatakana(pokemon.name)
            return normalizedQuery.allSatisfy { normalizedName.contains($0) }
        }
        .sorted { lhs, rhs in
            let lhsName = toKatakana(lhs.name)
            let rhsName = toKatakana(rhs.name)
            let lhsStarts = lhsName.hasPrefix(normalizedQuery)
            let rhsStarts = rhsName.hasPrefix(normalizedQuery)
            if lhsStarts != rhsStarts { return lhsStarts }
            return lhsName < rhsName
        }
    }

    static func load(from filename: String = "pokemon_speed_0909") -> [PokemonSpeed] {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "csv"),
              let content = try? String(contentsOf: url, encoding: .utf8) else {
            return []
        }

        let lines = content.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard lines.count > 1 else { return [] }

        return lines.dropFirst().enumerated().compactMap { index, line in
            let columns = line.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
            guard columns.count >= 8,
                  let speedBase = Int(columns[2]),
                  let speedMax = Int(columns[3]),
                  let speedSemi = Int(columns[4]),
                  let speedNeutral = Int(columns[5]),
                  let speedMin = Int(columns[6]),
                  let speedMinNoNature = Int(columns[7]) else {
                return nil
            }

            return PokemonSpeed(
                id: index,
                name: columns[0],
                imageURL: columns[1],
                speedBase: speedBase,
                speedMax: speedMax,
                speedSemi: speedSemi,
                speedNeutral: speedNeutral,
                speedMin: speedMin,
                speedMinNoNature: speedMinNoNature
            )
        }
    }
}

enum PokemonMegaEvolution {
    private static let megaPrefix = "メガ"

    static func megaForms(for pokemon: PokemonSpeed, in list: [PokemonSpeed]) -> [PokemonSpeed] {
        let prefix = megaPrefix + pokemon.name
        return list
            .filter { $0.name.hasPrefix(prefix) }
            .sorted { $0.name < $1.name }
    }

    static func baseForm(for pokemon: PokemonSpeed, in list: [PokemonSpeed]) -> PokemonSpeed? {
        guard pokemon.name.hasPrefix(megaPrefix) else { return nil }

        var candidate = String(pokemon.name.dropFirst(megaPrefix.count))
        if let exact = list.first(where: { $0.name == candidate }) {
            return exact
        }

        if candidate.hasSuffix("X") || candidate.hasSuffix("Y") || candidate.hasSuffix("Z") {
            candidate = String(candidate.dropLast())
            if let base = list.first(where: { $0.name == candidate }) {
                return base
            }
        }

        return nil
    }

    static func isMegaForm(_ pokemon: PokemonSpeed, in list: [PokemonSpeed]) -> Bool {
        baseForm(for: pokemon, in: list) != nil
    }

    static func canToggleMega(_ pokemon: PokemonSpeed?, in list: [PokemonSpeed]) -> Bool {
        guard let pokemon else { return false }
        return megaCycle(for: pokemon, in: list).count > 1
    }

    static func megaCycle(for pokemon: PokemonSpeed, in list: [PokemonSpeed]) -> [PokemonSpeed] {
        let base: PokemonSpeed
        if let baseForm = baseForm(for: pokemon, in: list) {
            base = baseForm
        } else {
            base = pokemon
        }

        let megas = megaForms(for: base, in: list)
        guard !megas.isEmpty else { return [base] }
        return [base] + megas
    }

    static func toggledPokemon(_ pokemon: PokemonSpeed, in list: [PokemonSpeed]) -> PokemonSpeed? {
        let cycle = megaCycle(for: pokemon, in: list)
        guard cycle.count > 1 else { return nil }
        guard let index = cycle.firstIndex(where: { $0.id == pokemon.id }) else {
            return cycle.first
        }
        return cycle[(index + 1) % cycle.count]
    }
}
