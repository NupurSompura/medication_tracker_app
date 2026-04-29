//  Services folder
//  MedicationLoader.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import Foundation

// Loads and decodes the static medication list from medicineList.json
func loadMedications() -> [StaticMedication] {
    guard let url = Bundle.main.url(
        forResource: "medicineList", withExtension: "json")
    else {
        print("JSON file not found")
        return []
    }
        
    do {
        let data = try Data(contentsOf: url)
        // Decode the JSON into an array of StaticMedication structs
        let decoded = try JSONDecoder().decode([StaticMedication].self, from: data)
        return decoded
    } catch {
        print("Error decoding JSON:", error)
        return []
    }
}
