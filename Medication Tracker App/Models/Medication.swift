//
//  Medication.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import Foundation

struct Medication: Identifiable, Codable {
    var id: Int
    var name: String
    var dosage: String
    var intervalHours: Int
    var description: String
}

struct MedicationData: Codable {
    let medications: [Medication]
}
