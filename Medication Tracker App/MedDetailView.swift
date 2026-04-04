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

    private var maxDose: Int {
        userMedication?.maxDose ??
        staticMedication?.maxDose ??
        activeMedication?.maxDose ??
        0
    }
    
    private var maxUnit: Int {
        userMedication?.maxUnit ??
        staticMedication?.maxUnit ??
        activeMedication?.maxUnit ??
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
            VStack(alignment: .center, spacing: 20) {
                VStack(alignment: .center, spacing: 8) {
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
                }.frame(maxWidth: .infinity)
                .padding(.horizontal)
                
                Divider()
                
                HStack {
                    VStack(alignment: .center, spacing: 4) {
                        Text("Dosage")
                            .appFont(weight: .semibold)
                            .foregroundColor(.secondary)
                        Text(dosage)
                            .appFont()
                    }.frame(maxWidth: .infinity)
                    VStack(alignment:.center, spacing: 4) {
                        if maxUnit > 0 {
                            Text("Unit Limit")
                                .appFont(weight: .semibold)
                                .foregroundColor(.secondary)
                            Text("\(maxUnit) Per Day")
                        }
                    }.frame(maxWidth: .infinity)
                }.padding(.horizontal)

                HStack {
                    VStack(alignment: .center,spacing: 4) {
                        Text("Frequency")
                            .appFont(weight: .semibold)
                            .foregroundColor(.secondary)
                        Text("Every \(intervalHours) hours")
                            .appFont()
                    }.frame(maxWidth: .infinity)
                    VStack(alignment: .center, spacing: 4) {
                        if maxDose > 0 {
                            Text("Dose Limit")
                                .appFont(weight: .semibold)
                                .foregroundColor(.secondary)
                            Text("\(maxDose) Doses Per Day")
                                .appFont()
                        }
                    }.frame(maxWidth: .infinity)
                }.padding(.horizontal)
                
                Divider()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Active Ingredients")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text(ingredient.joined(separator: ", "))
                        .appFont()
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal)
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Description")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text(med_description)
                        .appFont()
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                Divider()
                
                // only for active meds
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
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Medication Details")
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
                maxDose: 6,
                maxUnit: 3000,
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
                ingredient: ["Ibuprofen", "Paracetamol", "Diclofenac"],
                type: ["Pain", "Fever", "Sadness"],
                dosage: "200–400 mg",
                intervalHours: 6,
                maxDose: 4,
                maxUnit: 3000,
                med_description: "Used for pain, inflammation, and fever.",
                nextDose: Date().addingTimeInterval(3600 * 6)
            )
        )
        .environmentObject(FontManager())
    }
}
