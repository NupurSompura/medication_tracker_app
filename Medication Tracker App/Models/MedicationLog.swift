//
//  MedicationLog.swift
//  Medication Tracker App
//
//  Created by Nupur on 4/29/26.
//

import Foundation
import SwiftData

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
