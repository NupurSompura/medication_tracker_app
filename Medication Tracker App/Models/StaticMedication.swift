//
//  Medication.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import Foundation

// A Structure representing medications loaded from a JSON Dataset
// not stored in SwiftData, used as a static reference
struct StaticMedication: Codable, Identifiable {
    var id = UUID()
    var name: String
    var ingredient: [String] = [] // active ingredients
    var type: [String] = [] // helps to categorize the medication
    var dosage: String // single dose information
    var intervalHours: Int // minimum hours between doses
    var maxDose: Int // number of doses within 24 hours
    var maxUnit: Int // total units within 24 hours
    var med_description: String
    
    // matches keys from JSON
    enum CodingKeys: String, CodingKey {
        case name
        case ingredient
        case type
        case dosage
        case intervalHours
        case maxDose
        case maxUnit
        case med_description
    }
}
