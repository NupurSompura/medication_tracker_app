//
//  MedDetailView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 3/10/26.
//

import SwiftUI

// A unified detail screen that can display information for:
    // UserMedication (saved by user), StaticMedication (JSON Dataset), and ActiveMedication (scheduled + tracked)
// It normalizes all three into shared computed properties so the UI stays consistent
struct MedDetailView: View {
    @EnvironmentObject var fontManager: FontManager // font manager
    @Environment(\.colorScheme) private var colorScheme // Light/Dark Themes
    
    // Only one of these will be non‑nil depending on how the view was opened
    var userMedication: UserMedication?
    var staticMedication: StaticMedication?
    var activeMedication: ActiveMedication?
    
    // These computed properties pull from whichever model is available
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
    
    private var scheduleDays: [Int] {
        activeMedication?.scheduleDays ?? []
    }

    private var scheduleTimes: [Date] {
        activeMedication?.scheduleTimes ?? []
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
                    // Title + Type Chips
                    Text(name)
                        .appFont(weight: .bold)
                        .font(.largeTitle)
                    
                    StackLayout {
                        ForEach(type, id: \.self) { t in
                            Text(t)
                                .appFont()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(
                                            Color.accentColor.opacity(0.25)
                                        )
                                )
                        }
                    }
                }.frame(maxWidth: .infinity)
                .padding(.horizontal)
                
                Divider()
                
                // Dosage + Frequency
                HStack {
                    VStack(alignment: .center, spacing: 4) {
                        Text("Dosage")
                            .appFont(weight: .semibold)
                            .foregroundColor(.secondary)
                        Text(dosage)
                            .appFont()
                    }.frame(maxWidth: .infinity)
                    VStack(alignment: .center,spacing: 4) {
                        Text("Frequency")
                            .appFont(weight: .semibold)
                            .foregroundColor(.secondary)
                        Text("Every \(intervalHours) hours")
                            .appFont()
                    }.frame(maxWidth: .infinity)
                    
                }.padding(.horizontal)
                
                // Dose + Unit Limits
                HStack {
                    VStack(alignment: .center, spacing: 4) {
                        if maxDose > 0 {
                            Text("Dose Limit")
                                .appFont(weight: .semibold)
                                .foregroundColor(.secondary)
                            Text("\(maxDose) Doses Per Day")
                                .appFont()
                        }
                    }.frame(maxWidth: .infinity)
                    VStack(alignment:.center, spacing: 4) {
                        if maxUnit > 0 {
                            Text("Unit Limit")
                                .appFont(weight: .semibold)
                                .foregroundColor(.secondary)
                            Text("\(maxUnit) Per Day")
                                .appFont()
                        }
                    }.frame(maxWidth: .infinity)
                }.padding(.horizontal)
                
                Divider()
                
                // Active Ingredients
                VStack(alignment: .center, spacing: 4) {
                    Text("Active Ingredients")
                        .appFont(weight: .semibold)
                        .foregroundColor(.secondary)
                    Text(ingredient.joined(separator: ", "))
                        .appFont()
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal)
                
                // Description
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
                
                // Schedule - for active meds only
                if !scheduleDays.isEmpty {
                    VStack(alignment: .center, spacing: 8) {
                        Text("Schedule")
                            .appFont(weight: .semibold)
                            .foregroundColor(.secondary)
                        
                        Text(frequencyLabel(for: scheduleDays))
                            .appFont(weight: .semibold)
                            .foregroundColor(.accentColor)
                        
                        if !scheduleTimes.isEmpty {
                            StackLayout(spacing: 12) {
                                ForEach(scheduleTimes.sorted(), id: \.self) { time in
                                    Text(time.formatted(date: .omitted, time: .shortened))
                                        .appFont()
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(
                                                    Color.accentColor.opacity(0.25)
                                                )
                                        )
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
                }
                
                // Next Dose Date - only for active meds
                if let next = nextDose {
                    VStack(alignment: .center, spacing: 4) {
                        Text("Next Dose")
                            .appFont(weight:.semibold)
                            .foregroundColor(.secondary)
                        Text(next.formatted(date: .abbreviated, time: .shortened))
                            .appFont(weight: .semibold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.accentColor.opacity(0.25))
                            )
                            .foregroundColor(Color.accentColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Medication Details")
        .navigationBarTitleDisplayMode(.inline)
        // Edit button only for UserMedication
        .toolbar {
            if let med = userMedication {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: EditMedView(medication: med)) {
                        Image(systemName: "pencil.circle.fill")
                            .font(.title)
                    }
                }
            }
        }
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
                type: ["Pain", "Fever", "Sadness", "Sadness","Sadness", "Sadness"],
                dosage: "200–400 mg",
                intervalHours: 6,
                maxDose: 4,
                maxUnit: 3000,
                med_description: "Used for pain, inflammation, and fever.",
                scheduleDays: [0, 1, 2, 3, 4, 5, 6],
                scheduleTimes: [
                    Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!,
                    Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: Date())!,
                    Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date())!,
                    Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date())!,
                    Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date())!,

                ],
                nextDose: Date().addingTimeInterval(3600 * 6)
            )
        )
        .environmentObject(FontManager())
    }
}

#Preview("Static (No Limits) Med") {
    NavigationStack {
        MedDetailView(
            staticMedication: StaticMedication(
                name: "Tylenol",
                ingredient: ["Acetaminophen"],
                type: ["Pain", "Fever"],
                dosage: "500–1000 mg",
                intervalHours: 4,
                maxDose: 0,
                maxUnit: 0,
                med_description: "Used for pain and fever relief. Do not exceed 3000 mg per day."
            )
        )
        .environmentObject(FontManager())
    }
}
