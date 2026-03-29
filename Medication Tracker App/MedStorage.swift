//
//  MedStorage.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/23/26.
//

import Foundation
import Combine

class MedStorage: ObservableObject {
    // stores the medications created by the user
    @Published var userMeds: [Medication] = [] {
        // automatically persists when the list changes
        didSet {
            save()
        }
    }
    
    // UserDefaults key used to store user-created medications
    private let key = "savedUserMedications"
    
    // for initialization, loads previously saved user meds when app is launched
    init() {
        load()
    }
    
    // for adding a user-created medication
    // called from the CreateMedView
    func add(_ med: Medication) {
        userMeds.append(med)
    }
    
    // for deleting medications, (only for user created medications)
    func delete(at offsets: IndexSet) {
        for index in offsets.sorted() {
            userMeds.remove(at: index)
        }
    }
    
    // saves to UserDefaults
    // stores as encoded array into JSON
    private func save() {
        if let data = try? JSONEncoder().encode(userMeds) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    // decodes saved medications when app is started
    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let loadedMedications = try? JSONDecoder().decode([Medication].self, from: data) {
            userMeds = loadedMedications
        }
    }
}
