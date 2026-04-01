//
//  Dashboard.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/23/26.
//

import SwiftUI
import SwiftData

struct Dashboard: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var fontManager: FontManager
    
    @Query(sort: \ActiveMedication.nextDose)
    private var activeMeds: [ActiveMedication]
    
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
                Text("Due Medications")
                    .appFont(weight: .semibold)
                    .foregroundColor(.secondary)
                
                // message if no medications are due
                if dueSoon.isEmpty {
                    Text("No medications due within the next hour.")
                        .appFont()
                        .foregroundColor(.secondary)
                } else {
                    ForEach(dueSoon) { med in
                        DashboardCard(activeMed: med)
                    }
                }
            }
            .navigationTitle("Welcome Back!")
            .padding(.horizontal)
            .appFont(weight: .semibold)
        }
    }
}

// structure for card of each active medications to show on the dashboard
struct DashboardCard: View {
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

#Preview {
    Dashboard()
        .environmentObject(FontManager())
}
