//
//  UserMedication.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/29/26.
//

import Foundation
import SwiftData

// A SwiftData model representing a medication the user has created
// persists in the local SwiftData
@Model
class UserMedication {
    @Attribute(.unique) var id: UUID
    var name: String
    var ingredient: [String] = []
    var type: [String] = []
    var dosage: String
    var intervalHours: Int
    var maxDose: Int
    var maxUnit: Int
    var med_description: String
    var nextDose: Date? // date for next dose
    
    // Custom initializer for creating new user medications
    init(
        id: UUID = UUID(),
        name: String,
        ingredient: [String] = [],
        type: [String] = [],
        dosage: String,
        intervalHours: Int,
        maxDose: Int = 0,
        maxUnit: Int = 0,
        med_description: String,
        nextDose: Date? = nil,
    ) {
        self.id = id
        self.name = name
        self.ingredient = ingredient
        self.type = type
        self.dosage = dosage
        self.intervalHours = intervalHours
        self.maxDose = maxDose
        self.maxUnit = maxUnit
        self.med_description = med_description
        self.nextDose = nextDose
    }
}
