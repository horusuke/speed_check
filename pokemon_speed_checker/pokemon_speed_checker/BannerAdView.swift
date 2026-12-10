//
//  BannerAdView.swift
//  pokemon_speed_checker
//

import GoogleMobileAds
import SwiftUI
import UIKit

enum BannerAdSize {
    case standard
    case large

    var adSize: AdSize {
        switch self {
        case .standard:
            return AdSizeBanner
        case .large:
            return adSizeFor(cgSize: CGSize(width: 320, height: 270))
        }
    }
}

struct BannerAdView: View {
    let adUnitID: String
    let size: BannerAdSize

    @ObservedObject private var adConsent = AdConsentManager.shared

    init(
        adUnitID: String = AdMobConfig.mainBannerAdUnitID,
        size: BannerAdSize = .standard
    ) {
        self.adUnitID = adUnitID
        self.size = size
    }

    var body: some View {
        let adSize = size.adSize
        Group {
            if adConsent.isAdsReady {
                BannerViewContainer(adSize: adSize, adUnitID: adUnitID)
            } else {
                Color.clear
            }
        }
        .frame(width: adSize.size.width, height: adSize.size.height)
        .frame(maxWidth: .infinity)
    }
}

private struct BannerViewContainer: UIViewRepresentable {
    let adSize: AdSize
    let adUnitID: String

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.delegate = context.coordinator

        DispatchQueue.main.async {
            banner.rootViewController = Self.rootViewController
            banner.load(Request())
        }

        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    private static var rootViewController: UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }?
            .rootViewController
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            print("[AdMob] Banner loaded")
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            print("[AdMob] Banner failed: \(error.localizedDescription)")
        }
    }
}
