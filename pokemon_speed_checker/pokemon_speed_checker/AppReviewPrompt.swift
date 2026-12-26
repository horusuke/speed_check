//
//  AppReviewPrompt.swift
//  pokemon_speed_checker
//

import Foundation
import StoreKit
import UIKit

enum AppReviewPromptPolicy {
    static let waitingInterval: TimeInterval = 7 * 24 * 60 * 60

    static func shouldRequestReview(
        hasRequestedReview: Bool,
        firstOpenDate: Date?,
        now: Date
    ) -> Bool {
        guard !hasRequestedReview, let firstOpenDate else { return false }
        return now.timeIntervalSince(firstOpenDate) >= waitingInterval
    }
}

enum AppReviewPrompt {
    private static let firstOpenDateKey = "appReviewPromptFirstOpenDate"
    private static let hasRequestedReviewKey = "hasRequestedAppReview"
    private static let promptDelayNanoseconds: UInt64 = 2_000_000_000

    static func recordFirstOpenDateIfNeeded() {
        guard firstOpenDate == nil else { return }
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: firstOpenDateKey)
    }

    static func requestAfterLaunchIfNeeded() async {
        recordFirstOpenDateIfNeeded()
        try? await Task.sleep(nanoseconds: promptDelayNanoseconds)
        guard !Task.isCancelled else { return }
        guard shouldRequestReview else { return }
        guard presentSystemReviewPrompt() else { return }
        markReviewRequested()
    }

    private static var shouldRequestReview: Bool {
        AppReviewPromptPolicy.shouldRequestReview(
            hasRequestedReview: hasRequestedReview,
            firstOpenDate: firstOpenDate,
            now: Date()
        )
    }

    private static var firstOpenDate: Date? {
        let interval = UserDefaults.standard.double(forKey: firstOpenDateKey)
        guard interval > 0 else { return nil }
        return Date(timeIntervalSince1970: interval)
    }

    private static var hasRequestedReview: Bool {
        UserDefaults.standard.bool(forKey: hasRequestedReviewKey)
    }

    private static func presentSystemReviewPrompt() -> Bool {
        guard let windowScene = foregroundWindowScene() else { return false }

        if #available(iOS 16.0, *) {
            AppStore.requestReview(in: windowScene)
        } else {
            SKStoreReviewController.requestReview(in: windowScene)
        }
        return true
    }

    private static func foregroundWindowScene() -> UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
    }

    private static func markReviewRequested() {
        UserDefaults.standard.set(true, forKey: hasRequestedReviewKey)
    }
}
