//
//  ContentView.swift
//  pokemon_speed_checker
//
//  Created by shunsuke shigematsu on 2026/06/22.
//

import SwiftUI

private enum KeyboardFocusField: Hashable {
    case myEV
    case opponentEV
    case myRank
    case opponentRank
}

struct ContentView: View {
    private static let sharedPokemonList = PokemonSpeedLoader.load()
    private static let defaultMyPokemonName = "ピカチュウ"
    private static let defaultOpponentPokemonName = "ライチュウ"

    private let pokemonList = Self.sharedPokemonList

    private let mySectionColor = Color(red: 0.55, green: 0.82, blue: 0.96) // 水色
    private let opponentSectionColor = Color(red: 0.96, green: 0.58, blue: 0.68) // 赤

    @State private var myPokemonName = ""
    @State private var opponentPokemonName = ""
    @State private var mySelectedPokemon: PokemonSpeed? = initialPokemon(named: defaultMyPokemonName)
    @State private var opponentSelectedPokemon: PokemonSpeed? = initialPokemon(named: defaultOpponentPokemonName)
    @State private var myNatureMultiplier: SpeedNatureMultiplier = .neutral
    @State private var opponentNatureMultiplier: SpeedNatureMultiplier = .neutral
    @State private var myAbilityMultiplier: SpeedAbilityMultiplier = .neutral
    @State private var opponentAbilityMultiplier: SpeedAbilityMultiplier = .neutral
    @State private var mySpeedRankInput = SpeedRankInput()
    @State private var opponentSpeedRankInput = SpeedRankInput()
    @State private var mySpeedEVInput = SpeedEVInput()
    @State private var opponentSpeedEVInput = SpeedEVInput()
    @State private var myHasScarf = false
    @State private var opponentHasScarf = false
    @State private var myHasIronBall = false
    @State private var opponentHasIronBall = false
    @State private var myHasTailwind = false
    @State private var opponentHasTailwind = false
    @State private var myHasParalysis = false
    @State private var opponentHasParalysis = false
    @State private var isMySearchPresented = false
    @State private var isOpponentSearchPresented = false
    @State private var isSpeedComparisonPresented = false
    @FocusState private var keyboardFocus: KeyboardFocusField?

    private var myActualSpeed: Int? {
        guard let pokemon = mySelectedPokemon else { return nil }
        return SpeedCalculator.actualSpeed(
            pokemon: pokemon,
            natureMultiplier: myNatureMultiplier,
            abilityMultiplier: myAbilityMultiplier,
            speedEV: mySpeedEVInput.value,
            speedRank: mySpeedRankInput.rank,
            hasScarf: myHasScarf,
            hasIronBall: myHasIronBall,
            hasTailwind: myHasTailwind,
            hasParalysis: myHasParalysis
        )
    }

    private var opponentActualSpeed: Int? {
        guard let pokemon = opponentSelectedPokemon else { return nil }
        return SpeedCalculator.actualSpeed(
            pokemon: pokemon,
            natureMultiplier: opponentNatureMultiplier,
            abilityMultiplier: opponentAbilityMultiplier,
            speedEV: opponentSpeedEVInput.value,
            speedRank: opponentSpeedRankInput.rank,
            hasScarf: opponentHasScarf,
            hasIronBall: opponentHasIronBall,
            hasTailwind: opponentHasTailwind,
            hasParalysis: opponentHasParalysis
        )
    }

    var body: some View {
        AppNavigationContainer {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 24) {
                        pokemonInputSection(
                            title: "自分",
                            name: $myPokemonName,
                            natureMultiplier: $myNatureMultiplier,
                            abilityMultiplier: $myAbilityMultiplier,
                            speedRankInput: $mySpeedRankInput,
                            speedEVInput: $mySpeedEVInput,
                            hasScarf: $myHasScarf,
                            hasIronBall: $myHasIronBall,
                            hasTailwind: $myHasTailwind,
                            hasParalysis: $myHasParalysis,
                            selectedPokemon: $mySelectedPokemon,
                            isSearchPresented: $isMySearchPresented,
                            sectionColor: mySectionColor,
                            pokemonList: pokemonList,
                            evFocusField: .myEV,
                            rankFocusField: .myRank,
                            keyboardFocus: $keyboardFocus
                        )

                        pokemonInputSection(
                            title: "相手",
                            name: $opponentPokemonName,
                            natureMultiplier: $opponentNatureMultiplier,
                            abilityMultiplier: $opponentAbilityMultiplier,
                            speedRankInput: $opponentSpeedRankInput,
                            speedEVInput: $opponentSpeedEVInput,
                            hasScarf: $opponentHasScarf,
                            hasIronBall: $opponentHasIronBall,
                            hasTailwind: $opponentHasTailwind,
                            hasParalysis: $opponentHasParalysis,
                            selectedPokemon: $opponentSelectedPokemon,
                            isSearchPresented: $isOpponentSearchPresented,
                            sectionColor: opponentSectionColor,
                            pokemonList: pokemonList,
                            evFocusField: .opponentEV,
                            rankFocusField: .opponentRank,
                            keyboardFocus: $keyboardFocus
                        )
                    }
                    .padding()
                }

                selectedPokemonBottomBar
                if keyboardFocus == nil {
                    BannerAdView()
                }
            }
            .overlay {
                if isSpeedComparisonPresented {
                    SpeedComparisonOverlay(
                        mine: mySpeedComparisonSide,
                        opponent: opponentSpeedComparisonSide,
                        onDismiss: dismissSpeedComparison
                    )
                    .transition(.opacity)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("ポケモン素早さチェッカー")
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .keyboardToolbar(
                focus: $keyboardFocus,
                evShortcutFields: [.myEV, .opponentEV],
                onEVShortcut: setFocusedEVValue
            )
        }
    }

    private var mySpeedComparisonSide: SpeedComparisonSide {
        speedComparisonSide(
            title: "自分",
            pokemon: mySelectedPokemon,
            actualSpeed: myActualSpeed,
            evInput: mySpeedEVInput,
            rankInput: mySpeedRankInput,
            natureMultiplier: myNatureMultiplier,
            abilityMultiplier: myAbilityMultiplier,
            hasScarf: myHasScarf,
            hasIronBall: myHasIronBall,
            hasTailwind: myHasTailwind,
            hasParalysis: myHasParalysis,
            sectionColor: mySectionColor
        )
    }

    private var opponentSpeedComparisonSide: SpeedComparisonSide {
        speedComparisonSide(
            title: "相手",
            pokemon: opponentSelectedPokemon,
            actualSpeed: opponentActualSpeed,
            evInput: opponentSpeedEVInput,
            rankInput: opponentSpeedRankInput,
            natureMultiplier: opponentNatureMultiplier,
            abilityMultiplier: opponentAbilityMultiplier,
            hasScarf: opponentHasScarf,
            hasIronBall: opponentHasIronBall,
            hasTailwind: opponentHasTailwind,
            hasParalysis: opponentHasParalysis,
            sectionColor: opponentSectionColor
        )
    }

    private func presentSpeedComparison() {
        keyboardFocus = nil
        withAnimation(.easeInOut(duration: 0.2)) {
            isSpeedComparisonPresented = true
        }
    }

    private func dismissSpeedComparison() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isSpeedComparisonPresented = false
        }
    }

    private func speedComparisonSide(
        title: String,
        pokemon: PokemonSpeed?,
        actualSpeed: Int?,
        evInput: SpeedEVInput,
        rankInput: SpeedRankInput,
        natureMultiplier: SpeedNatureMultiplier,
        abilityMultiplier: SpeedAbilityMultiplier,
        hasScarf: Bool,
        hasIronBall: Bool,
        hasTailwind: Bool,
        hasParalysis: Bool,
        sectionColor: Color
    ) -> SpeedComparisonSide {
        SpeedComparisonSide(
            title: title,
            pokemon: pokemon,
            actualSpeed: actualSpeed,
            ev: evInput.value,
            rank: rankInput.rank,
            natureMultiplier: natureMultiplier,
            abilityMultiplier: abilityMultiplier,
            hasScarf: hasScarf,
            hasIronBall: hasIronBall,
            hasTailwind: hasTailwind,
            hasParalysis: hasParalysis,
            sectionColor: sectionColor
        )
    }

    private func setFocusedEVValue(_ value: Int) {
        switch keyboardFocus {
        case .myEV:
            var updated = mySpeedEVInput
            updated.setValue(value)
            mySpeedEVInput = updated
        case .opponentEV:
            var updated = opponentSpeedEVInput
            updated.setValue(value)
            opponentSpeedEVInput = updated
        default:
            break
        }
    }

    private static func initialPokemon(named name: String) -> PokemonSpeed? {
        sharedPokemonList.first { $0.name == name }
    }

    private var selectedPokemonBottomBar: some View {
        Button(action: presentSpeedComparison) {
            HStack(alignment: .center, spacing: 8) {
                BottomPokemonColumn(
                    title: "自分",
                    pokemon: mySelectedPokemon,
                    actualSpeed: myActualSpeed,
                    sectionColor: mySectionColor
                )

                Divider()
                    .frame(height: 80)

                BottomPokemonColumn(
                    title: "相手",
                    pokemon: opponentSelectedPokemon,
                    actualSpeed: opponentActualSpeed,
                    sectionColor: opponentSectionColor
                )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .buttonStyle(BottomBarPressStyle())
        .accessibilityHint("入力した数値と実数値を画面中央に表示")
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(.systemBackground))
        .overlay(alignment: .top) {
            Divider()
        }
    }

    @ViewBuilder
    private func pokemonInputSection(
        title: String,
        name: Binding<String>,
        natureMultiplier: Binding<SpeedNatureMultiplier>,
        abilityMultiplier: Binding<SpeedAbilityMultiplier>,
        speedRankInput: Binding<SpeedRankInput>,
        speedEVInput: Binding<SpeedEVInput>,
        hasScarf: Binding<Bool>,
        hasIronBall: Binding<Bool>,
        hasTailwind: Binding<Bool>,
        hasParalysis: Binding<Bool>,
        selectedPokemon: Binding<PokemonSpeed?>,
        isSearchPresented: Binding<Bool>,
        sectionColor: Color,
        pokemonList: [PokemonSpeed],
        evFocusField: KeyboardFocusField,
        rankFocusField: KeyboardFocusField,
        keyboardFocus: FocusState<KeyboardFocusField?>.Binding
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title2)
                .bold()

            HStack(spacing: 8) {
                Button {
                    isSearchPresented.wrappedValue = true
                } label: {
                    HStack {
                        Text(
                            name.wrappedValue.isEmpty
                                ? "ポケモン名を入力"
                                : name.wrappedValue
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .foregroundStyle(name.wrappedValue.isEmpty ? .secondary : .primary)

                        Spacer()

                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator), lineWidth: 0.5)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(.systemBackground))
                            )
                    )
                }
                .buttonStyle(.plain)

                if let pokemon = selectedPokemon.wrappedValue,
                   PokemonMegaEvolution.canToggleMega(pokemon, in: pokemonList) {
                    Button {
                        if let toggled = PokemonMegaEvolution.toggledPokemon(pokemon, in: pokemonList) {
                            selectedPokemon.wrappedValue = toggled
                            name.wrappedValue = toggled.name
                            PokemonSelectionHistory.add(name: toggled.name)
                        }
                    } label: {
                        Text("メガ")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        PokemonMegaEvolution.isMegaForm(pokemon, in: pokemonList)
                                            ? sectionColor.opacity(0.55)
                                            : Color(.secondarySystemBackground)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(.separator), lineWidth: 0.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .sheet(isPresented: isSearchPresented) {
                PokemonSearchSheet(
                    name: name,
                    selectedPokemon: selectedPokemon,
                    pokemonList: pokemonList
                )
            }

            HStack(spacing: 8) {
                Text("性格")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Picker("性格", selection: natureMultiplier) {
                    ForEach(SpeedNatureMultiplier.allCases) { multiplier in
                        Text(multiplier.label).tag(multiplier)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            HStack(spacing: 8) {
                Text("特性")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Picker("特性", selection: abilityMultiplier) {
                    ForEach(SpeedAbilityMultiplier.allCases) { multiplier in
                        Text(multiplier.label).tag(multiplier)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            SpeedEVInputView(
                pokemon: selectedPokemon.wrappedValue,
                input: speedEVInput,
                natureMultiplier: natureMultiplier.wrappedValue,
                abilityMultiplier: abilityMultiplier.wrappedValue,
                speedRank: speedRankInput.wrappedValue.rank,
                hasScarf: hasScarf.wrappedValue,
                hasIronBall: hasIronBall.wrappedValue,
                hasTailwind: hasTailwind.wrappedValue,
                hasParalysis: hasParalysis.wrappedValue,
                evFocusField: evFocusField,
                keyboardFocus: keyboardFocus
            )

            SpeedRankInputView(
                input: speedRankInput,
                rankFocusField: rankFocusField,
                keyboardFocus: keyboardFocus
            )

            Button {
                hasScarf.wrappedValue.toggle()
                if hasScarf.wrappedValue {
                    hasIronBall.wrappedValue = false
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: hasScarf.wrappedValue ? "checkmark.square.fill" : "square")
                        .foregroundStyle(hasScarf.wrappedValue ? Color.accentColor : .secondary)
                    Text("スカーフ")
                        .foregroundStyle(.primary)
                    Text("1.5倍")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Button {
                hasIronBall.wrappedValue.toggle()
                if hasIronBall.wrappedValue {
                    hasScarf.wrappedValue = false
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: hasIronBall.wrappedValue ? "checkmark.square.fill" : "square")
                        .foregroundStyle(hasIronBall.wrappedValue ? Color.accentColor : .secondary)
                    Text("くろいてっきゅう")
                        .foregroundStyle(.primary)
                    Text("0.5倍")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Button {
                hasTailwind.wrappedValue.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: hasTailwind.wrappedValue ? "checkmark.square.fill" : "square")
                        .foregroundStyle(hasTailwind.wrappedValue ? Color.accentColor : .secondary)
                    Text("おいかぜ")
                        .foregroundStyle(.primary)
                    Text("2倍")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Button {
                hasParalysis.wrappedValue.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: hasParalysis.wrappedValue ? "checkmark.square.fill" : "square")
                        .foregroundStyle(hasParalysis.wrappedValue ? Color.accentColor : .secondary)
                    Text("まひ")
                        .foregroundStyle(.primary)
                    Text("0.5倍")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(sectionColor.opacity(0.40))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(sectionColor.opacity(0.78), lineWidth: 1.2)
                )
        )
    }
}

private enum SearchCandidateRow: Identifiable {
    case pokemon(PokemonSpeed)
    case banner(Int)

    var id: String {
        switch self {
        case .pokemon(let pokemon):
            return "pokemon-\(pokemon.id)"
        case .banner(let index):
            return "banner-\(index)"
        }
    }
}

private struct PokemonSearchSheet: View {
    @Binding var name: String
    @Binding var selectedPokemon: PokemonSpeed?
    let pokemonList: [PokemonSpeed]

    @Environment(\.dismiss) private var dismiss
    @FocusState private var isSearchFocused: Bool
    @State private var searchQuery = ""
    @State private var historyNames = PokemonSelectionHistory.load()

    private var isSearchEmpty: Bool {
        searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var candidates: [PokemonSpeed] {
        PokemonSpeedLoader.search(query: searchQuery, in: pokemonList)
    }

    private var historyPokemon: [PokemonSpeed] {
        PokemonSelectionHistory.pokemons(for: historyNames, in: pokemonList)
    }

    private var candidateRows: [SearchCandidateRow] {
        rowsWithAds(from: candidates)
    }

    private var historyRows: [SearchCandidateRow] {
        rowsWithAds(from: historyPokemon)
    }

    private func rowsWithAds(from pokemons: [PokemonSpeed]) -> [SearchCandidateRow] {
        let adInterval = 20
        var rows: [SearchCandidateRow] = []
        for (offset, pokemon) in pokemons.enumerated() {
            rows.append(.pokemon(pokemon))
            let shownCount = offset + 1
            if shownCount % adInterval == 0 {
                rows.append(.banner(shownCount / adInterval))
            }
        }
        return rows
    }

    private func select(_ pokemon: PokemonSpeed) {
        name = pokemon.name
        selectedPokemon = pokemon
        PokemonSelectionHistory.add(name: pokemon.name)
        historyNames = PokemonSelectionHistory.load()
        dismiss()
    }

    @ViewBuilder
    private func pokemonAdRows(_ rows: [SearchCandidateRow]) -> some View {
        ForEach(rows) { row in
            switch row {
            case .pokemon(let pokemon):
                Button {
                    select(pokemon)
                } label: {
                    PokemonCandidateRow(pokemon: pokemon)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 2, trailing: 16))
            case .banner:
                BannerAdView(adUnitID: AdMobConfig.searchCandidateBannerAdUnitID)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }
        }

        BannerAdView(
            adUnitID: AdMobConfig.searchCandidateBottomBannerAdUnitID,
            size: .large
        )
        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
        .listRowSeparator(.hidden)
    }

    var body: some View {
        AppNavigationContainer {
            VStack(spacing: 0) {
                TextField("ポケモン名を入力", text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .padding()
                    .focused($isSearchFocused)

                if isSearchEmpty {
                    if historyPokemon.isEmpty {
                        SearchPlaceholderView(
                            title: "ポケモン名を入力",
                            systemImage: "magnifyingglass",
                            description: "ひらがな・カタカナで検索できます"
                        )
                    } else {
                        List {
                            Section("履歴") {
                                pokemonAdRows(historyRows)
                            }
                        }
                        .listStyle(.plain)
                    }
                } else if candidates.isEmpty {
                    SearchPlaceholderView(
                        title: "見つかりませんでした",
                        systemImage: "magnifyingglass",
                        description: "「\(searchQuery)」に一致するポケモンはありません"
                    )
                } else {
                    List {
                        pokemonAdRows(candidateRows)
                    }
                    .listStyle(.plain)
                }

                if !isSearchFocused {
                    BannerAdView(adUnitID: AdMobConfig.searchBannerAdUnitID)
                }
            }
            .navigationTitle("ポケモンを検索")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .keyboardDismissToolbar()
            .onAppear {
                searchQuery = name
                historyNames = PokemonSelectionHistory.load()
            }
        }
        .fullScreenSheetPresentation()
    }
}

private struct SpeedEVInputView: View {
    let pokemon: PokemonSpeed?
    @Binding var input: SpeedEVInput
    let natureMultiplier: SpeedNatureMultiplier
    let abilityMultiplier: SpeedAbilityMultiplier
    let speedRank: Int
    let hasScarf: Bool
    let hasIronBall: Bool
    let hasTailwind: Bool
    let hasParalysis: Bool
    let evFocusField: KeyboardFocusField
    var keyboardFocus: FocusState<KeyboardFocusField?>.Binding

    private var actualSpeed: Int? {
        guard let pokemon else { return nil }
        return SpeedCalculator.actualSpeed(
            pokemon: pokemon,
            natureMultiplier: natureMultiplier,
            abilityMultiplier: abilityMultiplier,
            speedEV: input.value,
            speedRank: speedRank,
            hasScarf: hasScarf,
            hasIronBall: hasIronBall,
            hasTailwind: hasTailwind,
            hasParalysis: hasParalysis
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Text("実数値")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let actualSpeed {
                    Text("\(actualSpeed)")
                        .font(.title2)
                        .bold()
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                        .frame(minWidth: 36, alignment: .leading)
                } else {
                    Text("—")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 36, alignment: .leading)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("能力ポイント")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    TextField("0〜32", text: $input.valueText)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                        .frame(maxWidth: 64)
                        .focused(keyboardFocus, equals: evFocusField)
                        .onValueChange(of: input.valueText) { newValue in
                            input.valueText = SpeedEVInput.sanitize(newValue)
                        }

                    Button {
                        var updated = input
                        updated.decrement()
                        input = updated
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 12, weight: .semibold))
                            .frame(width: 26, height: 26)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(input.value <= SpeedEV.minValue)

                    Button {
                        var updated = input
                        updated.increment()
                        input = updated
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .semibold))
                            .frame(width: 26, height: 26)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(input.value >= SpeedEV.maxValue)
                }
            }
        }
    }
}

private struct SpeedRankInputView: View {
    @Binding var input: SpeedRankInput
    let rankFocusField: KeyboardFocusField
    var keyboardFocus: FocusState<KeyboardFocusField?>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ランク補正")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Picker("符号", selection: $input.sign) {
                    ForEach(SpeedRankSign.allCases) { sign in
                        Text(sign.rawValue).tag(sign)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 100)

                TextField("0〜6", text: $input.magnitudeText)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .frame(maxWidth: 64)
                    .focused(keyboardFocus, equals: rankFocusField)
                    .onValueChange(of: input.magnitudeText) { newValue in
                        input.magnitudeText = SpeedRankInput.sanitizeMagnitude(newValue)
                    }

                Button {
                    var updated = input
                    updated.decrementRank()
                    input = updated
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(input.rank <= SpeedRank.range.lowerBound)

                Button {
                    var updated = input
                    updated.incrementRank()
                    input = updated
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(input.rank >= SpeedRank.range.upperBound)
            }
        }
    }
}

private struct PokemonCandidateRow: View {
    let pokemon: PokemonSpeed

    var body: some View {
        HStack(spacing: 8) {
            PokemonIconView(imagePath: pokemon.imageURL)
                .frame(width: 32, height: 32)

            Text(pokemon.name)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
    }
}

private struct BottomPokemonColumn: View {
    let title: String
    let pokemon: PokemonSpeed?
    let actualSpeed: Int?
    let sectionColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .bold()
                .foregroundStyle(.secondary)

            if let pokemon {
                HStack(spacing: 8) {
                    PokemonIconView(imagePath: pokemon.imageURL)
                        .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        if let actualSpeed {
                            Text("\(actualSpeed)")
                                .font(.title2)
                                .bold()
                                .minimumScaleFactor(0.75)
                                .lineLimit(1)
                        }

                        Text(pokemon.name)
                            .font(.caption2)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)

                        Text("種族値 \(pokemon.speedBase)")
                            .font(.caption2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }

                    Spacer(minLength: 0)
                }
            } else {
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.15))
                        .frame(width: 44, height: 44)

                    Text("未選択")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(sectionColor.opacity(0.36))
        )
    }
}

private struct BottomBarPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.55 : 1)
    }
}

private struct SpeedComparisonSide {
    let title: String
    let pokemon: PokemonSpeed?
    let actualSpeed: Int?
    let ev: Int
    let rank: Int
    let natureMultiplier: SpeedNatureMultiplier
    let abilityMultiplier: SpeedAbilityMultiplier
    let hasScarf: Bool
    let hasIronBall: Bool
    let hasTailwind: Bool
    let hasParalysis: Bool
    let sectionColor: Color

    var hasModifier: Bool {
        hasScarf || hasIronBall || hasTailwind || hasParalysis
    }

    var modifierText: String {
        var items: [String] = []
        if hasScarf { items.append("スカーフ") }
        if hasIronBall { items.append("くろいてっきゅう") }
        if hasTailwind { items.append("おいかぜ") }
        if hasParalysis { items.append("まひ") }
        if items.isEmpty { return "なし" }
        return items.joined(separator: "・")
    }
}

private struct SpeedComparisonOverlay: View {
    let mine: SpeedComparisonSide
    let opponent: SpeedComparisonSide
    let onDismiss: () -> Void

    private var showsModifiers: Bool {
        mine.hasModifier || opponent.hasModifier
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            comparisonCard
                .frame(maxWidth: 420)
                .padding(.horizontal, 16)
                .padding(.vertical, 24)
        }
        .accessibilityAddTraits(.isModal)
    }

    private var comparisonCard: some View {
        VStack(spacing: 14) {
            comparisonHeader
            HStack(alignment: .top, spacing: 8) {
                SpeedComparisonColumn(side: mine, showsModifiers: showsModifiers)
                SpeedComparisonColumn(side: opponent, showsModifiers: showsModifiers)
            }
            Button(action: onDismiss) {
                Text("閉じる")
                    .fontWeight(.regular)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.separator), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.18), radius: 16, y: 6)
    }

    private var comparisonHeader: some View {
        Text("素早さ")
            .font(.headline)
            .fontWeight(.regular)
            .frame(maxWidth: .infinity)
    }
}

private struct SpeedComparisonColumn: View {
    let side: SpeedComparisonSide
    let showsModifiers: Bool

    var body: some View {
        VStack(spacing: 10) {
            columnHeader
            valueBlock(title: "実数値", value: actualSpeedText, isEmphasized: true)
            Divider()
            Text("性格 \(side.natureMultiplier.label)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("特性 \(side.abilityMultiplier.label)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            valueBlock(title: "能力ポイント", value: "\(side.ev)", isEmphasized: false)
            valueBlock(title: "ランク補正", value: SpeedRank.label(for: side.rank), isEmphasized: false)
            if showsModifiers {
                Text(side.modifierText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, minHeight: 28)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(side.sectionColor.opacity(0.36))
        )
    }

    private var actualSpeedText: String {
        side.actualSpeed.map(String.init) ?? "—"
    }

    private var columnHeader: some View {
        VStack(spacing: 4) {
            Text(side.title)
                .font(.caption)
                .foregroundStyle(.secondary)

            if let pokemon = side.pokemon {
                PokemonIconView(imagePath: pokemon.imageURL)
                    .frame(width: 40, height: 40)
                Text(pokemon.name)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text("種族値 \(pokemon.speedBase)")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            } else {
                Text("未選択")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(height: 56)
            }
        }
    }

    private func valueBlock(title: String, value: String, isEmphasized: Bool) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(isEmphasized ? .system(size: 34, weight: .bold, design: .rounded) : .title3)
                .fontWeight(isEmphasized ? .bold : .regular)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
