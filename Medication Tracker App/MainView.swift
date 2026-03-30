//
//  MainView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/1/26.
//

import SwiftUI

struct MainView: View {
    var body: some View {
        TabView {
            Dashboard()
                .tabItem {
                    Label("Dashboard", systemImage: "house.circle")
                }
            ActiveMedsListView()
                .tabItem {
                    Label("List", systemImage: "cross.vial")
                }
            MedListView()
                .tabItem {
                    Label("Add Medication", systemImage: "plus")
                }
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear.circle")
                }
            UserProfileView()
                .tabItem {
                    Label("Account", systemImage: "person.circle")
                }
        }
    }
}

#Preview {
    MainView()
        .environmentObject(MedStorage())
        .environmentObject(FontManager())
}
