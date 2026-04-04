//
//  Dashboard.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/23/26.
//

import SwiftUI
import SwiftData
import Combine

struct Dashboard: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    
    @Query(sort: \ActiveMedication.nextDose)
    private var activeMeds: [ActiveMedication]
    
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    
    // for overdue meds
    var overdue: [ActiveMedication] {
            let now = Date()
            return activeMeds.filter { med in
                if let next = med.nextDose {
                    return next < now
                }
                return false
            }
        }
    
    // filters medications that are due in the next hour
    var dueSoon: [ActiveMedication] {
        let now = Date()
        let oneHourFromNow = now.addingTimeInterval(3600)
        
        return activeMeds.filter { med in
            if let next = med.nextDose {
                return next > now && next <= oneHourFromNow
            }
            return false
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing:24) {
                // Overdue section
                if !overdue.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Overdue")
                            .appFont(weight: .semibold)
                            .foregroundColor(.secondary)
                        
                        ForEach(overdue) { med in
                            NavigationLink(destination: MedDetailView(activeMedication: med)) {
                                DashboardCard(activeMed: med)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    // message if no medications are due
                    if dueSoon.isEmpty && overdue.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.largeTitle)
                            Text("You're all caught up!")
                                .appFont(weight: .semibold)
                                .foregroundColor(.secondary)
                            Text("No medications due in the next hour.")
                                .appFont()
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                    } else if overdue.isEmpty {
                        Text("No medications due within the next hour.")
                            .appFont()
                            .foregroundColor(.secondary)
                    } else {
                        if !dueSoon.isEmpty {
                            Text("Medication Due Soon")
                                .appFont(weight: .semibold)
                                .foregroundColor(.secondary)
                            ForEach(dueSoon) { med in
                                NavigationLink(destination: MedDetailView(activeMedication: med)) {
                                    DashboardCard(activeMed: med)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                    }
                }
                if !activeMeds.isEmpty {
                    Text("\(activeMeds.count) medication(s) active")
                        .appFont()
                        .foregroundColor(.blue).frame(maxWidth: .infinity)
                        .padding(.top, 40)
                }
            }
            .navigationTitle("Welcome Back!")
            .padding(.horizontal)
            .appFont(weight: .semibold)
            .onReceive(timer) { _ in
                _ = activeMeds.count
            }
        }
    }
}

// structure for card of each active medications to show on the dashboard
struct DashboardCard: View {
    @Environment(\.modelContext) private var context
    @Bindable var activeMed: ActiveMedication
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(activeMed.name)
                .appFont(weight: .semibold)
            
            Text(activeMed.dosage)
                .appFont()
                .foregroundColor(.secondary)
            
            if let next = activeMed.nextDose {
                let now = Date()
                if next < now {
                    Text("Overdue since \(next.formatted(date: .omitted, time: .shortened))")
                        .appFont()
                        .foregroundColor(.red)
                } else {
                    Text("Due at \(next.formatted(date: .omitted, time: .shortened))")
                        .appFont(weight: .light)
                        .foregroundColor(.secondary)
                }
            } else {
                    Text("Due at unknown")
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
        .frame(maxWidth: .infinity,alignment: .leading)
        .background(Color.blue.opacity(0.20))
        .cornerRadius(12)
    }
    
    private func takeMedication() {
        let interval = Double(activeMed.intervalHours) * 3600
        activeMed.nextDose = Date().addingTimeInterval(interval)
    }
    
    private func deleteActiveMed() {
        context.delete(activeMed)
    }
}

#Preview("PopulatedView") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: ActiveMedication.self, configurations: config)
        
        let overdue = ActiveMedication(
            name: "Tylenol",
            ingredient: ["Acetaminophen"],
            type: ["Pain", "Fever"],
            dosage: "500–1000 mg",
            intervalHours: 4,
            med_description: "Used for pain and fever relief.",
            nextDose: Date().addingTimeInterval(-3600)
        )
        
        let dueSoon = ActiveMedication(
            name: "Advil",
            ingredient: ["Ibuprofen"],
            type: ["Pain", "Fever"],
            dosage: "200–400 mg",
            intervalHours: 6,
            med_description: "Used for pain, inflammation, and fever.",
            nextDose: Date().addingTimeInterval(1800)
        )
        
        let later = ActiveMedication(
            name: "Claritin",
            ingredient: ["Loratadine"],
            type: ["Allergy"],
            dosage: "10 mg",
            intervalHours: 24,
            med_description: "Antihistamine for allergy symptoms.",
            nextDose: Date().addingTimeInterval(7200)
        )
        
        container.mainContext.insert(overdue)
        container.mainContext.insert(dueSoon)
        container.mainContext.insert(later)
        
        return Dashboard()
            .modelContainer(container)
            .environmentObject(FontManager())
}

#Preview("No Medications") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: ActiveMedication.self, configurations: config)
    
    let later = ActiveMedication(
        name: "Claritin",
        ingredient: ["Loratadine"],
        type: ["Allergy"],
        dosage: "10 mg",
        intervalHours: 24,
        med_description: "Antihistamine for allergy symptoms.",
        nextDose: Date().addingTimeInterval(7200)
    )
    
    container.mainContext.insert(later)
    
    return Dashboard()
        .modelContainer(container)
        .environmentObject(FontManager())
}
