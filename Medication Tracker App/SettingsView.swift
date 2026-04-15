//
//  SettingsView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var fontManager: FontManager
    
    @AppStorage("reminderEnabled") private var remindersEnabled = true
    @AppStorage("reminderSound") private var reminderSound = true
    @AppStorage("vibrationEnabled") private var vibrationEnabled = true
    @AppStorage("selectedTheme") private var themes = "system"
    @AppStorage("fontSize") private var fontSize: Double = 17.0
    
    @State private var tempFontSize: Double = 17.0
    
    init() {
        let saved = UserDefaults.standard.double(forKey: "fontSize")
        _tempFontSize = State(initialValue: saved == 0.0 ? 17.0 : saved)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Notifications").appFont(weight: .semibold)) {
                    Toggle("Enable Reminders", isOn: $remindersEnabled)
                        .appFont()
                        .tint(.accentColor)
                    Toggle("Play Sound", isOn: $reminderSound)
                        .appFont()
                        .tint(.accentColor)
                    Toggle("Vibration", isOn: $vibrationEnabled)
                        .appFont()
                        .tint(.accentColor)
                }
                
                Section(header: Text("Appearance").appFont(weight: .semibold)) {
                    Picker("Theme", selection: $themes) {
                        Text("System").tag("system").appFont()
                        Text("Light").tag("light").appFont()
                        Text("Dark").tag("dark").appFont()
                    }
                    .appFont()
                }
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
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(FontManager())
}
