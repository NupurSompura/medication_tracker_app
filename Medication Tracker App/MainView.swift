//
//  MainView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/1/26.
//

import SwiftUI

// Main tab-based container for the entire app
// Each tab loads one of the core feature screens.
struct MainView: View {
    var body: some View {
        TabView {
            // Dashboard: shows streaks, overdue meds, and due‑soon meds
            Dashboard()
                .tabItem {
                    Label("Dashboard", systemImage: "house.circle")
                }
            // Active Medications: list of medications currently being taken
            ActiveMedsListView()
                .tabItem {
                    Label("List", systemImage: "cross.vial")
                }
            // Medication Library: browse static meds and add to active list
            MedListView()
                .tabItem {
                    Label("Add Medication", systemImage: "plus")
                }
            // Settings: font size, notification preferences, etc.
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear.circle")
                }
            // User Profile: account info, app preferences, etc.
            UserProfileView()
                .tabItem {
                    Label("Account", systemImage: "person.circle")
                }
        }
    }
}

#Preview {
    MainView()
        .environmentObject(FontManager())
}
