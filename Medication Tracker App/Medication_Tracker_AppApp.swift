//
//  Medication_Tracker_AppApp.swift
//  Medication Tracker App
//
//  Created by Nupur on 2/17/26.
//

import SwiftUI
import SwiftData
import Combine
import UserNotifications

// Entry point of application
// Handles notification setup, default user settings, theme selection, and initializes SwiftData Model Containers
@main
struct Medication_Tracker_AppApp: App {
    // Stores the user's preferred theme (light / dark / system)
    @AppStorage("selectedTheme") private var themes = "system"
    
    // Global font manager for custom font
    @StateObject var fontManager = FontManager()
    
    // Live query of all active medications so notifications can be scheduled on launch
    @Query private var activeMeds: [ActiveMedication]
    
    init() {
        // Register custom notification actions (e.g., Snooze, Take Now)
        NotificationManager.registerNotificationCategories()
        // assign delegate before permission
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
        // requests notification permissions
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge, .criticalAlert]) {
            granted, error in
            if granted {
                print("Notifications allowed")
            } else {
                print("Notifications denied")
            }
        }
        
        // Customize navigation bar fonts globally
        let largeTitleAttibutes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Quicksand-Bold", size: 34) ?? UIFont.boldSystemFont(ofSize: 34)
            ]
        let titleAttibutes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Quicksand-SemiBold", size: 24) ?? UIFont.systemFont(ofSize: 24)
        ]
        UINavigationBar.appearance().largeTitleTextAttributes = largeTitleAttibutes
        UINavigationBar.appearance().titleTextAttributes = titleAttibutes
        
        // Initialize default user profile values if missing
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "name") == nil {
            defaults.set("Your Name", forKey: "name")
        }
        if defaults.string(forKey: "email") == nil {
            defaults.set("your@email.com" , forKey: "email")
        }
        if defaults.integer(forKey: "age") == 0 {
            defaults.set(21 , forKey: "age")
        }
        if defaults.string(forKey: "gender") == nil {
            defaults.set("" , forKey: "gender")
        }
        
        // Initialize reminder settings only once
        if !defaults.bool(forKey: "reminderEnabledSet") {
            defaults.set(true, forKey: "reminderEnabled")
            defaults.set(true, forKey: "reminderSound")
            defaults.set(5, forKey: "snoozeDuration")
            defaults.set(0, forKey: "reminderLeadTime")
            defaults.set(30, forKey: "shiftThreshold")
            defaults.set(true, forKey: "reminderEnabledSet")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainView()
                // Schedules notifications for all active medications when app launches
                .onAppear {
                    for med in activeMeds {
                        NotificationManager.scheduleNotification(for: med)
                    }
                }
                .environmentObject(fontManager)
                .preferredColorScheme(
                    themes == "light" ? .light :
                    themes == "dark" ? .dark :
                    nil
                )
        }
        // SwiftData model container for all persistent models
        .modelContainer(for:
            [UserMedication.self,
             ActiveMedication.self,
             MedicationLog.self,
        ])
    }
}
