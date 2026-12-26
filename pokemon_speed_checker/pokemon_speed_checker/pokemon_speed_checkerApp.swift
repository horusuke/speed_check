//
//  pokemon_speed_checkerApp.swift
//  pokemon_speed_checker
//
//  Created by shunsuke shigematsu on 2026/06/22.
//

import SwiftUI

@main
struct pokemon_speed_checkerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    AppReviewPrompt.recordFirstOpenDateIfNeeded()
                    await AdConsentManager.shared.gatherConsentAndStartAdsIfNeeded()
                    await AppReviewPrompt.requestAfterLaunchIfNeeded()
                }
        }
    }
}
