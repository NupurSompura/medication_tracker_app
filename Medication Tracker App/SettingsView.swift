//
//  SettingsView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

// Settings screen for notification behavior, theme selection, and font size
// Uses @AppStorage to persist user preferences across launches
struct SettingsView: View {
    @EnvironmentObject var fontManager: FontManager
    
    // Notification Settings
    @AppStorage("reminderEnabled") private var remindersEnabled = true
    @AppStorage("reminderSound") private var reminderSound = true
    @AppStorage("snoozeDuration") private var snoozeDuration: Int = 5
    @AppStorage("reminderLeadTime") private var reminderLeadTime: Int = 0
    @AppStorage("shiftThreshold") private var shiftThreshold: Int = 30
    
    // Appearence Settings
    @AppStorage("selectedTheme") private var themes = "system"
    @AppStorage("fontSize") private var fontSize: Double = 17.0
    
    // Temporary slider value before applying
    @State private var tempFontSize: Double = 17.0
    
    // Initializer - loads saved size or defailts to 17
    init() {
        let saved = UserDefaults.standard.double(forKey: "fontSize")
        _tempFontSize = State(initialValue: saved == 0.0 ? 17.0 : saved)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Notification Section
                Section(header: Text("Notifications").appFont(weight: .semibold)) {
                    Toggle("Enable Reminders", isOn: $remindersEnabled)
                        .appFont()
                        .tint(.accentColor)
                    Toggle("Play Sound", isOn: $reminderSound)
                        .appFont()
                        .tint(.accentColor)
                    
                    // Snooze duration picker
                    HStack {
                        Text("Snooze Duration")
                            .appFont()
                        Spacer()
                        Menu {
                            Button("5 min") { snoozeDuration = 5 }
                            Button("10 min") { snoozeDuration = 10 }
                            Button("15 min") { snoozeDuration = 15 }
                        } label: {
                            HStack(spacing: 4) {
                                Text("\(snoozeDuration) min")
                            .appFont(weight: .medium)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                    }
                    
                    // Lead-time picker
                    HStack {
                        Text("Remind Me")
                            .appFont()
                        Spacer()
                        Menu {
                            Button("At dose time") { reminderLeadTime = 0 }
                            Button("5 min before") { reminderLeadTime = 5 }
                            Button("10 min before") { reminderLeadTime = 10 }
                            Button("15 min before") { reminderLeadTime = 15 }
                            Button("30 min before") { reminderLeadTime = 30 }
                        } label: {
                            HStack(spacing: 4) {
                                Text(reminderLeadTime == 0 ? "At dose time" : "\(reminderLeadTime) min before")
                                    .appFont(weight: .medium)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                    }
                    
                    // Shift threshold picker
                    HStack {
                        Text("Shift Schedule After")
                            .appFont()
                        Spacer()
                        Menu {
                            Button("5 min") {shiftThreshold = 5}
                            Button("10 min") {shiftThreshold = 10}
                            Button("15 min") {shiftThreshold = 15}
                            Button("30 min") {shiftThreshold = 30}
                            Button("1 hour") {shiftThreshold = 60}
                        } label: {
                            HStack(spacing: 4) {
                                Text(shiftThreshold >= 60 ? "1 hr late" : "\(shiftThreshold) min late")
                                    .appFont(weight: .medium)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                    }
                }
                
                // Appearence Section
                Section(header: Text("Appearance").appFont(weight: .semibold)) {
                    HStack {
                        Text("Theme")
                            .appFont()
                        Spacer()
                        Menu {
                            Button("System") {themes = "system"}
                            Button("Light") {themes = "light"}
                            Button("Dark") {themes = "dark"}
                        } label: {
                            HStack(spacing: 4) {
                                Text(themes.capitalized)
                                    .appFont(weight: .medium)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(.accentColor)
                        }
                    }
                }
                // Font Size Section
                Section(header: Text("Font Size").appFont(weight: .semibold)) {
                    VStack(alignment: .leading, spacing: 10) {
                        Slider(value: $tempFontSize, in: 17...30) {
                            Text("Font Size").appFont()
                        }
                        Text("Preview Text")
                            .font(.system(size: tempFontSize))
                            .appFont()
                            .padding(.top, 4)
                        Button("Apply") {
                            fontManager.baseSize = tempFontSize
                        }
                        .appFont(weight: .bold)
                        .buttonStyle(.borderedProminent)
                        .padding(.top, 6)
                    }
                }
            }
            .navigationTitle("Settings")
            .appFont(weight: .semibold)
            // Disable all notifications when reminders are turned off
            .onChange(of: remindersEnabled) { oldChange, newChange in
                if !newChange {
                    NotificationManager.cancelAll()
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(FontManager())
}
