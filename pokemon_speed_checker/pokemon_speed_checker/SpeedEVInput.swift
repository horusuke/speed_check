//
//  SpeedEVInput.swift
//  pokemon_speed_checker
//

import Foundation

struct SpeedEVInput: Equatable {
    var valueText: String = "32"

    var value: Int {
        min(max(Int(valueText) ?? 0, 0), SpeedEV.maxValue)
    }

    mutating func increment() {
        setValue(value + 1)
    }

    mutating func decrement() {
        setValue(value - 1)
    }

    mutating func setValue(_ newValue: Int) {
        let clamped = min(max(newValue, SpeedEV.minValue), SpeedEV.maxValue)
        valueText = String(clamped)
    }

    static func sanitize(_ text: String) -> String {
        let digits = text.filter(\.isNumber)
        guard !digits.isEmpty else { return "0" }
        let value = min(Int(digits) ?? 0, SpeedEV.maxValue)
        return String(value)
    }
}

enum SpeedEV {
    static let minValue = 0
    static let maxValue = 32
    static let range = minValue...maxValue
}
