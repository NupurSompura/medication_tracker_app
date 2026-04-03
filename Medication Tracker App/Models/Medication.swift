//
//  Medication.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import Foundation
import SwiftData

struct StaticMedication: Codable, Identifiable {
    var id = UUID()
    var name: String
    var ingredient: [String] = []
    var type: [String] = []
    var dosage: String
    var intervalHours: Int
    var med_description: String
    
    enum CodingKeys: String, CodingKey {
        case name
        case ingredient
        case type
        case dosage
        case intervalHours
        case med_description
    }
}

@Model
class UserMedication {
    @Attribute(.unique) var id: UUID
    var name: String
    var ingredient: [String] = []
    var type: [String] = []
    var dosage: String
    var intervalHours: Int
    var med_description: String
    var nextDose: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        ingredient: [String] = [],
        type: [String] = [],
        dosage: String,
        intervalHours: Int,
        med_description: String,
        nextDose: Date? = nil,
    ) {
        self.id = id
        self.name = name
        self.ingredient = ingredient
        self.type = type
        self.dosage = dosage
        self.intervalHours = intervalHours
        self.med_description = med_description
        self.nextDose = nextDose
    }
}

@Model
class ActiveMedication {
    @Attribute(.unique) var id: UUID
    var name: String
    var ingredient: [String] = []
    var type: [String] = []
    var dosage: String
    var intervalHours: Int
    var med_description: String
    var nextDose: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        ingredient: [String] = [],
        type: [String] = [],
        dosage: String,
        intervalHours: Int,
        med_description: String,
        nextDose: Date? = nil,
    ) {
        self.id = id
        self.name = name
        self.ingredient = ingredient
        self.type = type
        self.dosage = dosage
        self.intervalHours = intervalHours
        self.med_description = med_description
        self.nextDose = nextDose
    }
}
