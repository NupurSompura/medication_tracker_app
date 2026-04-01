//
//  ActiveMedsListView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/30/26.
//

import Foundation
import SwiftUI
import SwiftData

struct ActiveMedsListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    
    @Query(sort: \ActiveMedication.nextDose)
    private var activeMeds: [ActiveMedication]
        
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                if activeMeds.isEmpty {
                    Text("No active medications currently.")
                        .appFont()
                        .foregroundColor(.secondary)
                        .padding(.top)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(activeMeds) { med in
                                ActiveMedCard(activeMed: med)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Active Medications")
            .padding(.horizontal)
            .appFont(weight: .semibold)
        }
    }
}

struct ActiveMedCard: View {
    @Environment(\.modelContext) private var context
    let activeMed: ActiveMedication
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(activeMed.name)
                .appFont(weight: .semibold)
            
            Text(activeMed.dosage)
                .appFont()
                .foregroundColor(.secondary)
            
            if let next = activeMed.nextDose {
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
                    takeMedication()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Delete") {
                    deleteActiveMed()
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
                
            }
            .appFont(weight: .bold)
            .padding(.top, 4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.20))
        .cornerRadius(12)
    }
    
    // updates the nextDose for the medication taken
    private func takeMedication() {
        let interval = Double(activeMed.intervalHours) * 3600
        activeMed.nextDose = Date().addingTimeInterval(interval)
    }
    
    private func deleteActiveMed() {
        context.delete(activeMed)
    }
}

#Preview {
    ActiveMedsListView()
        .environmentObject(FontManager())
}
