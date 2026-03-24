//
//  MedStorage.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/23/26.
//

import Foundation
import Combine

class MedStorage: ObservableObject {
    @Published var medications: [Medication] = [] {
        didSet {
            save()
        }
    }
    
    private let key = "savedMedications"
    
    init() {
        load()
    }
    
    func add(_ med: Medication) {
        medications.append(med)
    }
    
    func remove(_ med: Medication) {
        medications.removeAll { $0.id == med.id }
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(medications) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let loadedMedications = try? JSONDecoder().decode([Medication].self, from: data) {
            medications = loadedMedications
        }
    }
}
