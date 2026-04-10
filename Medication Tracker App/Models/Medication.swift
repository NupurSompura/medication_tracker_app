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
    var maxDose: Int
    var maxUnit: Int
    var med_description: String
    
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
    var nextDose: Date?
    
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
    var scheduleDays: [Int] = []
    var scheduleTimes: [Date] = []
    var frequency: String = "custom"
    var hasLimit: Bool = false
    var allowShift : Bool = false
    var nextDose: Date?
    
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

@Model
class MedicationLog {
    @Attribute(.unique) var id: UUID
    var medicationName: String
    var scheduledTime: Date
    var takenTime: Date
    var wasTakenOnTime: Bool
    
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
