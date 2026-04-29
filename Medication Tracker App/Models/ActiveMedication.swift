//
//  ActiveMedication.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/29/26.
//

import Foundation
import SwiftData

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
