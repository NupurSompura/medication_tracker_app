//
//  MedDetailView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import SwiftUI

struct MedDetailView: View {
    @EnvironmentObject var fontManager: FontManager
    var userMedication: UserMedication?
    var staticMedication: StaticMedication?
    var activeMedication: ActiveMedication?
    
    // helps to create uniform view
    private var name: String {
            userMedication?.name ??
            staticMedication?.name ??
            activeMedication?.name ??
            "Unknown Medication"
        }
    
    private var ingredient: [String] {
        userMedication?.ingredient ??
        staticMedication?.ingredient ??
        activeMedication?.ingredient ??
        []
    }
    
    private var type: [String] {
        userMedication?.type ??
        staticMedication?.type ??
        activeMedication?.type ??
        []
    }
        
        private var dosage: String {
            userMedication?.dosage ??
            staticMedication?.dosage ??
            activeMedication?.dosage ??
            "Unknown Dosage"
        }
        
        private var intervalHours: Int {
            userMedication?.intervalHours ??
            staticMedication?.intervalHours ??
            activeMedication?.intervalHours ??
            0
        }
        
        private var med_description: String {
            userMedication?.med_description ??
            staticMedication?.med_description ??
            activeMedication?.med_description ??
            "No description available."
        }
        
    // Static meds do not have nextDose
        private var nextDose: Date? {
            userMedication?.nextDose ??
            activeMedication?.nextDose
        }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(name)
                        .appFont(weight: .bold)
                        .font(.largeTitle)
                    
                    HStack {
                        ForEach(type, id: \.self) { t in
                            Text(t)
                                .appFont()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.15))
                                .cornerRadius(8)
                        }
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Ingredients")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text(ingredient.joined(separator: ", "))
                        .appFont()
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Dosage")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text(dosage)
                        .appFont()
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Frequency")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text("Every \(intervalHours) hours")
                        .appFont()
                }
                
                // only for active and user meds
                if let next = nextDose {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Next Dose")
                            .appFont(weight:.semibold)
                            .foregroundColor(.secondary)
                        Text(next.formatted(date: .omitted, time: .shortened))
                            .appFont(weight: .semibold)
                            .foregroundColor(.blue)
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Description")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text(med_description)
                        .appFont()
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Test with static medication
#Preview("Static Med") {
    NavigationStack {
        MedDetailView(
            staticMedication: StaticMedication(
                name: "Tylenol",
                ingredient: ["Acetaminophen"],
                type: ["Pain", "Fever"],
                dosage: "500–1000 mg",
                intervalHours: 4,
                med_description: "Used for pain and fever relief. Do not exceed 3000 mg per day."
            )
        )
        .environmentObject(FontManager())
    }
}

// Test with active medication
#Preview("Active Med") {
    NavigationStack {
        MedDetailView(
            activeMedication: ActiveMedication(
                name: "Tester",
                ingredient: ["Ibuprofen"],
                type: ["Pain", "Fever"],
                dosage: "200–400 mg",
                intervalHours: 6,
                med_description: "Used for pain, inflammation, and fever.",
                nextDose: Date().addingTimeInterval(3600 * 6)
            )
        )
        .environmentObject(FontManager())
    }
}
