//
//  ActiveMedsListView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/30/26.
//

import Foundation
import SwiftUI

struct ActiveMedsListView: View {
    @EnvironmentObject var medStorage: MedStorage
    @EnvironmentObject var fontManager: FontManager
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Text("Active Medications")
                    .appFont(weight: .semibold)
                    .foregroundColor(.secondary)
                
                if medStorage.activeMeds.isEmpty {
                    Text("No active medications currently.")
                        .appFont()
                        .foregroundColor(.secondary)
                        .padding(.top)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(medStorage.activeMeds) { med in
                                ActiveMedCard(medication: med, onRemove: {
                                    medStorage.removeActiveMed(med)
                                }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.horizontal)
            .navigationTitle("Active Medications")
            .appFont(weight: .semibold)
        }
    }
}

struct ActiveMedCard: View {
    @EnvironmentObject var medStorage: MedStorage
    let medication: Medication
    let onRemove: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(medication.name)
                .appFont(weight: .semibold)
            
            Text(medication.dosage)
                .appFont()
                .foregroundColor(.secondary)
            
            Text("Next dose: \(medication.nextDose.formatted(date: .omitted, time: .shortened))")
                .appFont(weight: .light)
                .foregroundColor(.secondary)
            
            HStack {
                Button("Take") {
                    medStorage.updateNextDose(for: medication)
                }
                .buttonStyle(.borderedProminent)
                
                Button("Delete") {
                    medStorage.removeActiveMed(medication)
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
                
            }
            .appFont(weight: .bold)
            .buttonStyle(.bordered)
            .padding(.top, 4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.green.opacity(0.20))
        .cornerRadius(12)
    }
}

#Preview {
    ActiveMedsListView()
//    ActiveMedCard(
//            medication: Medication(name: "Test", dosage: "10mg", intervalHours: 8, description: "Test", nextDose: Date()),
//            onRemove: {}
//        )
        .environmentObject(MedStorage())
        .environmentObject(FontManager())
}
