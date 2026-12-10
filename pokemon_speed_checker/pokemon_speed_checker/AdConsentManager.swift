//
//  AdConsentManager.swift
//  pokemon_speed_checker
//

import Combine
import Foundation
import GoogleMobileAds
import UserMessagingPlatform

final class AdConsentManager: ObservableObject {
    static let shared = AdConsentManager()

    @Published private(set) var isAdsReady = false
    @Published private(set) var isPrivacyOptionsRequired = false

    private var isMobileAdsStartCalled = false
    private var hasStartedConsentFlow = false

    var canRequestAds: Bool {
        ConsentInformation.shared.canRequestAds
    }

    @MainActor
    func gatherConsentAndStartAdsIfNeeded() async {
        guard !hasStartedConsentFlow else { return }
        hasStartedConsentFlow = true

        let parameters = RequestParameters()
        #if DEBUG
        let debugSettings = DebugSettings()
        debugSettings.testDeviceIdentifiers = AdMobConfig.testDeviceIdentifiers
        parameters.debugSettings = debugSettings
        #endif

        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                ConsentInformation.shared.requestConsentInfoUpdate(with: parameters) { requestConsentError in
                    if let requestConsentError {
                        continuation.resume(throwing: requestConsentError)
                    } else {
                        continuation.resume()
                    }
                }
            }

            // 前回セッションの同意で広告可能な場合は、フォーム表示前にSDKを起動する
            startGoogleMobileAdsSDKIfNeeded()

            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            print("[AdMob] Consent gathering failed: \(error.localizedDescription)")
        }

        isPrivacyOptionsRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
        startGoogleMobileAdsSDKIfNeeded()
    }

    @MainActor
    func presentPrivacyOptionsForm() async throws {
        try await ConsentForm.presentPrivacyOptionsForm(from: nil)
    }

    @MainActor
    private func startGoogleMobileAdsSDKIfNeeded() {
        guard canRequestAds, !isMobileAdsStartCalled else { return }

        isMobileAdsStartCalled = true

        #if DEBUG
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = AdMobConfig.testDeviceIdentifiers
        #endif
        MobileAds.shared.start()
        isAdsReady = true
    }
}
