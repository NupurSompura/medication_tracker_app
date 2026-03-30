//
//  Medication_Tracker_AppApp.swift
//  Medication Tracker App
//
//  Created by Nupur on 2/17/26.
//

import SwiftUI
import CoreData
import Combine

@main
struct Medication_Tracker_AppApp: App {
    @AppStorage("selectedTheme") private var themes = "system"
    @StateObject var fontManager = FontManager()
    let persistenceController = PersistenceController.shared
    
    @StateObject var medStorage = MedStorage()
    
    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) {
            granted, error in
            if granted {
                print("Notifications allowed")
            } else {
                print("Notifications denied")
            }
        }
        
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "name") == nil {
            defaults.set("Pacific Tiger", forKey: "name")
        }
        if defaults.string(forKey: "email") == nil {
            defaults.set("tiger@u.pacific.edu" , forKey: "email")
        }
        if defaults.integer(forKey: "age") == 0 {
            defaults.set(21 , forKey: "age")
        }
        if defaults.string(forKey: "gender") == nil {
            defaults.set("Tiger" , forKey: "gender")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(medStorage)
                .environmentObject(fontManager)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .preferredColorScheme(
                    themes == "light" ? .light :
                    themes == "dark" ? .dark :
                    nil
                )
            //AddMedView()
                //.environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
