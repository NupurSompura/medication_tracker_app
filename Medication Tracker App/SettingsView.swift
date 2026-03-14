//
//  SettingsView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("reminderEnabled") private var remindersEnabled = true
    @AppStorage("reminderSound") private var reminderSound = true
    @AppStorage("vibrationEnabled") private var vibrationEnabled = true
    @AppStorage("selectedTheme") private var themes = "system"
    @AppStorage("fontSize") private var fontSize: Double = 14.0
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Notifications")) {
                    Toggle("Enable Reminders", isOn: $remindersEnabled)
                    Toggle("Play Sound", isOn: $reminderSound)
                    Toggle("Vibration", isOn: $vibrationEnabled)
                }
                
                Section(header: Text("Appearance")) {
                    Picker("Theme", selection: $themes) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Preview Theme")
                            .font(.headline)
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(previewBackgroundColor)
                                .frame(height: 100)
                                .shadow(radius: 5)
                            VStack(spacing: 10) {
                                Image("AppIcon")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                            }
                            Text("Welcome to the Settings Menu")
                                .font(.largeTitle)
                                .multilineTextAlignment(.center)
                                .foregroundColor(previewTextColor)
                        }
                    }
                }
                Section(header: Text("Font Size")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Slider(value: $fontSize, in: 12...30) {
                            Text("Font Size")
                        }
                        Text("Preview Text")
                            .font(.system(size: fontSize))
                            .padding(.top, 4)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
    
    private var previewBackgroundColor: Color {
            switch themes {
            case "light": return Color.white
            case "dark": return Color.black
            default: return Color(UIColor.systemBackground)
            }
        }

    private var previewTextColor: Color {
        switch themes {
        case "light": return Color.black
        case "dark": return Color.white
        default: return Color.primary
        }
    }
}

#Preview {
    SettingsView()
}
