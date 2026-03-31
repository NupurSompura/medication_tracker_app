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
            saveUserMeds()
        }
    }
    
    @Published var activeMeds: [Medication] = [] {
        didSet {
            saveActiveMeds()
        }
    }
    
    // UserDefaults key used to store user-created medications and active medications
    private let userkey = "savedUserMedications"
    private let activekey = "savedActiveMedications"
    
    // for initialization, loads previously saved user meds when app is launched
    init() {
        loadUserMeds()
        loadActiveMeds()
    }
    
    // for adding a user-created medication
    // called from the CreateMedView
    func addUserMeds(_ med: Medication) {
        userMeds.append(med)
    }
    
    // for deleting medications, (only for user created medications)
    func deleteUserMeds(at offsets: IndexSet) {
        for index in offsets.sorted() {
            userMeds.remove(at: index)
        }
    }
    
    // saves to UserDefaults
    // stores as encoded array into JSON
    private func saveUserMeds() {
        if let data = try? JSONEncoder().encode(userMeds) {
            UserDefaults.standard.set(data, forKey: userkey)
        }
    }
    
    // decodes saved medications when app is started
    private func loadUserMeds() {
        if let data = UserDefaults.standard.data(forKey: userkey),
           let loadedMedications = try? JSONDecoder().decode([Medication].self, from: data) {
            userMeds = loadedMedications
        }
    }
    
    // Same as above for Active Medications
    func addActiveMed(_ med: Medication) {
        if !activeMeds.contains(where: { $0.id == med.id }) {
            var newMed = med
            
            let interval = Double(med.intervalHours) * 3600
            newMed.nextDose = Date().addingTimeInterval(interval)
            activeMeds.append(newMed)
        }
    }
    
    func removeActiveMed(_ med: Medication) {
        activeMeds.removeAll { $0.id == med.id }
    }
    
    private func saveActiveMeds() {
        if let data = try? JSONEncoder().encode(activeMeds) {
            UserDefaults.standard.set(data, forKey: activekey)
        }
    }
    
    private func loadActiveMeds() {
        if let data = UserDefaults.standard.data(forKey: activekey),
           let loadedActive = try? JSONDecoder().decode([Medication].self, from: data) {
            activeMeds = loadedActive
        }
    }
    
    func updateNextDose(for medID: UUID) {
        if let index = activeMeds.firstIndex(where: {$0.id == medID}) {
            let interval = Double(activeMeds[index].intervalHours) * 3600
            activeMeds[index].nextDose = Date().addingTimeInterval(interval)
            // for testing
            //print("intervalHours =", activeMeds[index].intervalHours)
        }
    }
}
