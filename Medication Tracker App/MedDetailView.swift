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
            VStack(spacing: 20) {
                Text(name)
                    .appFont(weight: .bold)
                    .font(.largeTitle)
                
                Text("Dosage: \(dosage)")
                    .appFont()
                
                Text("Take Every: \(intervalHours) Hours")
                    .appFont()
                
                // only for active and user meds
                if let next = nextDose {
                                    Text("Next dose at: \(next.formatted(date: .omitted, time: .shortened))")
                                        .appFont(weight: .semibold)
                                        .foregroundColor(.blue)
                                }
                
                Text(med_description)
                    .appFont()
                    .multilineTextAlignment(.center)
                    .padding()
                
                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    MedDetailView()
        .environmentObject(FontManager())
//    VStack {
//            MedDetailView(
//                medication: UserMedication(
//                    name: "Ibuprofen",
//                    dosage: "200mg",
//                    intervalHours: 8,
//                    med_description: "Take with food.",
//                    nextDose: Date().addingTimeInterval(3600)
//                )
//            )
//            .environmentObject(FontManager())
//    }
}
