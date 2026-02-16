//
//  MainTabView.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Log", systemImage: "plus.circle.fill") {
                LogView()
            }

            Tab("History", systemImage: "clock.arrow.counter.clockwise") {
                HistoryView()
            }

            Tab("Account", systemImage: "person.crop.circle") {
                AccountView()
            }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(PersistenceController.preview.container)
}
