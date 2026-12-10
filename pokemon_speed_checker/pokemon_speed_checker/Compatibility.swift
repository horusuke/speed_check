//
//  Compatibility.swift
//  pokemon_speed_checker
//

import SwiftUI
import UIKit

struct AppNavigationContainer<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                content()
            }
        } else {
            NavigationView {
                content()
            }
            .navigationViewStyle(.stack)
        }
    }
}

extension View {
    func onValueChange<V: Equatable>(of value: V, perform action: @escaping (V) -> Void) -> some View {
        Group {
            if #available(iOS 17.0, *) {
                onChange(of: value) { _, newValue in
                    action(newValue)
                }
            } else {
                onChange(of: value, perform: action)
            }
        }
    }

    @ViewBuilder
    func fullScreenSheetPresentation() -> some View {
        if #available(iOS 16.0, *) {
            presentationDetents([.large])
                .presentationDragIndicator(.visible)
        } else {
            self
        }
    }

    func keyboardToolbar<Focus: Hashable>(
        focus: FocusState<Focus?>.Binding,
        evShortcutFields: [Focus],
        onEVShortcut: @escaping (Int) -> Void
    ) -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if let current = focus.wrappedValue, evShortcutFields.contains(current) {
                    Button("0") {
                        onEVShortcut(0)
                    }
                    Button("32") {
                        onEVShortcut(32)
                    }
                }
                Spacer()
                Button("閉じる") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil,
                        from: nil,
                        for: nil
                    )
                }
            }
        }
    }

    func keyboardDismissToolbar() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("閉じる") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil,
                        from: nil,
                        for: nil
                    )
                }
            }
        }
    }
}

struct SearchPlaceholderView: View {
    let title: String
    let systemImage: String
    let description: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text(title)
                .font(.headline)
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
