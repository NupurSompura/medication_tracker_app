//
//  Medication_Tracker_AppApp.swift
//  Medication Tracker App
//
//  Created by Nupur on 2/17/26.
//

import SwiftUI
import CoreData

@main
struct Medication_Tracker_AppApp: App {
    @AppStorage("themes") private var themes = "system"
    let persistenceController = PersistenceController.shared
    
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
