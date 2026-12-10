//
//  SpeedRank.swift
//  pokemon_speed_checker
//

import Foundation

enum SpeedRankSign: String, CaseIterable, Identifiable {
    case plus = "+"
    case minus = "−"

    var id: String { rawValue }
}

struct SpeedRankInput: Equatable {
    var sign: SpeedRankSign = .plus
    var magnitudeText: String = "0"

    var rank: Int {
        let magnitude = min(max(Int(magnitudeText) ?? 0, 0), SpeedRank.maxMagnitude)
        if magnitude == 0 { return 0 }
        return sign == .plus ? magnitude : -magnitude
    }

    mutating func incrementRank() {
        setRank(rank + 1)
    }

    mutating func decrementRank() {
        setRank(rank - 1)
    }

    mutating func setRank(_ newRank: Int) {
        let clamped = min(max(newRank, SpeedRank.range.lowerBound), SpeedRank.range.upperBound)
        if clamped == 0 {
            magnitudeText = "0"
            return
        }
        if clamped > 0 {
            sign = .plus
            magnitudeText = String(clamped)
        } else {
            sign = .minus
            magnitudeText = String(-clamped)
        }
    }

    static func sanitizeMagnitude(_ text: String) -> String {
        let digits = text.filter(\.isNumber)
        guard !digits.isEmpty else { return "0" }
        let value = min(Int(digits) ?? 0, SpeedRank.maxMagnitude)
        return String(value)
    }
}

enum SpeedRank {
    static let maxMagnitude = 6
    static let range = -maxMagnitude...maxMagnitude

    static func label(for rank: Int) -> String {
        if rank > 0 { return "+\(rank)" }
        if rank < 0 { return "\(rank)" }
        return "±0"
    }

    static func multiplier(for rank: Int) -> Double {
        let clamped = min(max(rank, range.lowerBound), range.upperBound)
        if clamped >= 0 {
            return Double(2 + clamped) / 2.0
        }
        return 2.0 / Double(2 - clamped)
    }

    static func adjustedSpeed(baseSpeed: Int, rank: Int) -> Int {
        Int(floor(Double(baseSpeed) * multiplier(for: rank)))
    }
}
