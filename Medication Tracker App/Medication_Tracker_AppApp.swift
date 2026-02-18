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
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
