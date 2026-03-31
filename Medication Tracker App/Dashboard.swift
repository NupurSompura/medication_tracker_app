//
//  Dashboard.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/23/26.
//

import SwiftUI

struct Dashboard: View {
    @EnvironmentObject var medStorage: MedStorage
    @EnvironmentObject var fontManager: FontManager
    
    // will be used later after actveMeds is implemented
    // hard-coded medications
    let staticMeds = loadMedications()
    
    // filters medications that are due in the next hour
    var dueSoon: [Medication] {
        let now = Date()
        let oneHourFromNow = now.addingTimeInterval(3600)
        
        // change medStorage.userMeds -> activeMeds list later
        // filters active meds that need to be taken in the next hour
        return medStorage.activeMeds.filter { med in
            if let next = med.nextDose {
                return next > now && next <= oneHourFromNow
            }
            return false
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing:24) {
                Text("Due Medications")
                    .appFont(weight: .semibold)
                    .foregroundColor(.secondary)
                
                // message if no medications are due
                if dueSoon.isEmpty {
                    Text("No medications due within the next hour.")
                        .appFont()
                        .foregroundColor(.secondary)
                } else {
                    // will be implemented when activeMeds in implemented
                    ForEach(dueSoon) { med in
                        DashboardCard(
                            medID: med.id,
                            onDelete: {
                                medStorage.removeActiveMed(med)
                            }
                        )
                        .environmentObject(medStorage)
                    }
                }
            }
            .navigationTitle("Welcome Back")
            .padding(.horizontal)
            .appFont(weight: .semibold)
        }
    }
}

// structure for card of each active medications to show on the dashboard
struct DashboardCard: View {
    @EnvironmentObject var medStorage: MedStorage
    let medID: UUID
    let onDelete: () -> Void
    
    var medication: Medication? {
        medStorage.activeMeds.first(where: { $0.id == medID })
    }
    
    var body: some View {
        if let medication = medication {
            VStack(alignment: .leading, spacing: 8) {
                Text(medication.name)
                    .appFont(weight: .semibold)
                
                Text(medication.dosage)
                    .appFont()
                    .foregroundColor(.secondary)
                
                if let next = medication.nextDose {
                    Text("Due at \(next.formatted(date: .omitted, time: .shortened))")
                        .appFont(weight: .light)
                        .foregroundColor(.secondary)
                } else {
                    Text("Due at unknown")
                        .appFont(weight: .light)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Button("Take") {
                        medStorage.updateNextDose(for: medID)
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Delete") {
                        onDelete()
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.red)
                }
                .appFont(weight: .bold)
                .buttonStyle(.borderedProminent)
                .padding(.top, 4)
            }
            .padding()
            .frame(maxWidth: .infinity,alignment: .leading)
            .background(Color.blue.opacity(0.20))
            .cornerRadius(12)
        }
    }
}

#Preview {
    Dashboard()
        .environmentObject(MedStorage())
        .environmentObject(FontManager())
}
