//
//  AccountView.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import SwiftUI

struct AccountView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("Default Unit", value: "kg")
                }

                Section {
                    Link(destination: URL(string: "https://apple.com")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    Label("Rate the App", systemImage: "star")
                }
            }
            .navigationTitle("Account")
        }
    }
}

#Preview {
    AccountView()
}
