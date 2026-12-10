//
//  SpeedCalculator.swift
//  pokemon_speed_checker
//

import Foundation

enum SpeedCalculator {
    /// yakkun.com の素早さ表に基づく
    /// - 最高(最速): 性格×1.1 / 努力値32
    /// - 準(準速): 性格×1.0 / 努力値32
    /// - 無振: 性格×1.0 / 努力値0
    /// - 最低(最遅): 性格×0.9 / 努力値0
    static func actualSpeed(
        pokemon: PokemonSpeed,
        natureMultiplier: SpeedNatureMultiplier,
        abilityMultiplier: SpeedAbilityMultiplier,
        speedEV: Int,
        speedRank: Int,
        hasScarf: Bool,
        hasIronBall: Bool,
        hasTailwind: Bool,
        hasParalysis: Bool
    ) -> Int {
        let baseSpeed = speedAtEV(
            pokemon: pokemon,
            natureMultiplier: natureMultiplier,
            speedEV: speedEV
        )

        var speed = Double(baseSpeed)
        speed *= abilityMultiplier.multiplier
        if hasScarf { speed *= 1.5 }
        if hasIronBall { speed *= 0.5 }
        if hasTailwind { speed *= 2.0 }

        let withModifiers = Int(floor(speed))
        let withRank = SpeedRank.adjustedSpeed(baseSpeed: withModifiers, rank: speedRank)

        if hasParalysis {
            return Int(floor(Double(withRank) * 0.5))
        }
        return withRank
    }

    private static func speedAtEV(
        pokemon: PokemonSpeed,
        natureMultiplier: SpeedNatureMultiplier,
        speedEV: Int
    ) -> Int {
        let clampedEV = min(max(speedEV, SpeedEV.minValue), SpeedEV.maxValue)
        // チャンピオンズ: 無振実数値 + 努力値（1ポイントで素早さ+1）のあと性格補正
        let neutralSpeed = pokemon.speedNeutral + clampedEV
        return Int(floor(Double(neutralSpeed) * natureMultiplier.multiplier))
    }
}
