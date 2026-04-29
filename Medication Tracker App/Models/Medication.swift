//
//  Medication.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import Foundation
import SwiftData

// A Structure representing medications loaded from a json Dataset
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
    
    // matches keys from json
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

// A SwiftData model representing medications currently being taken
// including scheduling information and dose rules
@Model
class ActiveMedication {
    @Attribute(.unique) var id: UUID
    var name: String
    var ingredient: [String] = []
    var type: [String] = []
    var dosage: String
    var intervalHours: Int
    var maxDose: Int
    var maxUnit: Int
    var med_description: String
    var scheduleDays: [Int] = [] // represents days of the week (0-6)
    var scheduleTimes: [Date] = [] // represents specific times
    var frequency: String = "custom" // represents schedule frequency Ex. Weekly, Daily
    var hasLimit: Bool = false // check for maxDose, maxUnit rules
    var allowShift : Bool = false // check for if schedule can be shifted
    var nextDose: Date? // next scheduled dose
    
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
        scheduleDays: [Int] = [],
        scheduleTimes: [Date] = [],
        frequency: String = "custom",
        hasLimit: Bool = false,
        allowShift : Bool = false,
        nextDose: Date? = nil
        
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
        self.scheduleDays = scheduleDays
        self.scheduleTimes = scheduleTimes
        self.frequency = frequency
        self.hasLimit = hasLimit
        self.allowShift = allowShift
        self.nextDose = nextDose
    }
}

// A SwiftData model representing a log entry for a taken dose
// Used for streaks, adherence tracking, and history
@Model
class MedicationLog {
    @Attribute(.unique) var id: UUID
    var medicationName: String
    var scheduledTime: Date // scheduled time when medication should be taken
    var takenTime: Date // time user took medication
    var wasTakenOnTime: Bool // checks if dose was taken on time
    
    init(
        id: UUID = UUID(),
        medicationName: String,
        scheduledTime: Date,
        takenTime: Date,
        wasTakenOnTime: Bool
    ) {
        self.id = id
        self.medicationName = medicationName
        self.scheduledTime = scheduledTime
        self.takenTime = takenTime
        self.wasTakenOnTime = wasTakenOnTime
    }
}
