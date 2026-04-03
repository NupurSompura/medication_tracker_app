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
                                NavigationLink(destination: MedDetailView(activeMedication: med)) {
                                    ActiveMedCard(activeMed: med)
                                }
                                .buttonStyle(.plain)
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
    @Bindable var activeMed: ActiveMedication
    
    var cardColor: Color {
        guard let next = activeMed.nextDose else { return .blue }
        let now = Date()
        if next < now {
            return .red
        } else if next <= now.addingTimeInterval(3600) {
            return .yellow
        } else {
            return .blue
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(activeMed.name)
                .appFont(weight: .bold)
            
//            if !activeMed.ingredient.isEmpty {
//                Text(activeMed.ingredient.joined(separator: ", "))
//                    .appFont()
//                    .foregroundColor(.secondary)
//                    .font(.caption)
//            }
            
//            if !activeMed.type.isEmpty {
//                HStack {
//                    ForEach(activeMed.type, id: \.self) { type in
//                        Text(type)
//                            .appFont()
//                            .font(.caption)
//                            .foregroundColor(Color.blue.opacity(1.15))
//                            .padding(.horizontal, 8)
//                            .padding(.vertical, 3)
//                            .cornerRadius(6)
//                    }
//                }
//            }
            
//            Text(activeMed.dosage)
//                .appFont()
//                .foregroundColor(.secondary)
            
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
        .background(cardColor.opacity(0.20))
        .cornerRadius(12)
    }
    
    // updates the nextDose for the medication taken
    private func takeMedication() {
        let interval = Double(activeMed.intervalHours) * 3600
        activeMed.nextDose = Date().addingTimeInterval(interval)
        
        do {
            try context.save()
        } catch {
            print("Save failed: \(error)")
        }
    }
    
    private func deleteActiveMed() {
        context.delete(activeMed)
    }
    
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: ActiveMedication.self, configurations: config)
        
        let sample1 = ActiveMedication(
            name: "Tylenol",
            ingredient: ["Acetaminophen"],
            type: ["Pain", "Fever"],
            dosage: "500–1000 mg",
            intervalHours: 4,
            med_description: "Used for pain and fever relief.",
            nextDose: Date().addingTimeInterval(3600)
        )
        
        let sample3 = ActiveMedication(
            name: "Benadryl",
            ingredient: ["Diphenhydramine"],
            type: ["Allergy", "Sleep"],
            dosage: "25–50 mg",
            intervalHours: 6,
            med_description: "Used for allergies and sometimes as a sleep aid.",
            nextDose: nil
        )
        
        let sample4 = ActiveMedication(
            name: "Aleve",
            ingredient: ["Naproxen"],
            type: ["Pain"],
            dosage: "220 mg",
            intervalHours: 8,
            med_description: "Long-lasting pain reliever.",
            nextDose: Date().addingTimeInterval(-3600)
            // 1 hour ago = overdue
        )
    
    container.mainContext.insert(sample1)
    container.mainContext.insert(sample3)
    container.mainContext.insert(sample4)
    
    return ActiveMedsListView()
        .modelContainer(container)
        .environmentObject(FontManager())
}
