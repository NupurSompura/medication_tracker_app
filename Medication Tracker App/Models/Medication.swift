//
//  Medication.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import Foundation

struct Medication: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var dosage: String
    var intervalHours: Int
    var description: String
    var nextDose: Date? = nil
}

extension Medication {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.id = (try? container.decode(UUID.self, forKey: .id)) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.dosage = try container.decode(String.self, forKey: .dosage)
        self.intervalHours = try container.decode(Int.self, forKey: .intervalHours)
        self.description = try container.decode(String.self, forKey: .description)
        self.nextDose = Date().addingTimeInterval(3600)
    }
}

struct MedicationData: Codable {
    let medications: [Medication]
}
