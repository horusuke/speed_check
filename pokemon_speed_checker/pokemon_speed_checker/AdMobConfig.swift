//
//  AdMobConfig.swift
//  pokemon_speed_checker
//

enum AdMobConfig {
    /// Debug: Google公式テストID（誤クリック・アカウント停止防止）
    /// Release: AdMobコンソールの本番バナーID

    /// メイン画面下部
    static let mainBannerAdUnitID: String = {
        #if DEBUG
        return "ca-app-pub-3940256099942544/2435281174"
        #else
        return "ca-app-pub-5306753291876049/3431333298"
        #endif
    }()

    /// ポケモン検索シート下部
    static let searchBannerAdUnitID: String = {
        #if DEBUG
        return "ca-app-pub-3940256099942544/2435281174"
        #else
        return "ca-app-pub-5306753291876049/4889966185"
        #endif
    }()

    /// ポケモン検索の候補欄。20匹ごとに1つ
    static let searchCandidateBannerAdUnitID: String = {
        #if DEBUG
        return "ca-app-pub-3940256099942544/2435281174"
        #else
        return "ca-app-pub-5306753291876049/9509955205"
        #endif
    }()

    /// ポケモン検索の候補欄一番下。大きめバナー
    static let searchCandidateBottomBannerAdUnitID: String = {
        #if DEBUG
        return "ca-app-pub-3940256099942544/2435281174"
        #else
        return "ca-app-pub-5306753291876049/8647379804"
        #endif
    }()

    #if DEBUG
    /// 実機コンソールに出たテスト端末ID。本番ビルドには含めない。
    static let testDeviceIdentifiers = ["7b5bf0522354a8850b15eae8359f7e14"]
    #endif
}
