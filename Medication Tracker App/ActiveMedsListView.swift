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
                                ActiveMedCard(medID: med.id,
                                    onRemove: {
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
    let medID: UUID
    let onRemove: () -> Void
    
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
                    Text("Next dose: \(next.formatted(date: .omitted, time: .shortened))")
                        .appFont(weight: .light)
                        .foregroundColor(.secondary)
                } else {
                    Text("Next dose: Not scheduled")
                            .appFont(weight: .light)
                            .foregroundColor(.secondary)
                }
                
                HStack {
                    Button("Take") {
                        medStorage.updateNextDose(for: medID)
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
            .background(Color.blue.opacity(0.20))
            .cornerRadius(12)
        }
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
