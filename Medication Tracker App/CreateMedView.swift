//
//  CreateMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/23/26.
//

import Foundation
import SwiftUI

struct CreateMedView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var fontManager: FontManager
    
    let onSave: (Medication) -> Void
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var intervalHours = 8
    @State private var description = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Medication Details").appFont(weight: .semibold)) {
                    TextField("Name", text: $name).appFont()
                    TextField("Dosage (e.g. 200mg)", text: $dosage).appFont()
                    
                    Stepper("Every \(intervalHours) hours",
                            value: $intervalHours,
                            in: 1...24).appFont()
                    
                    TextField("Description (optional)", text: $description).appFont()
                }
            }
            .navigationTitle("Add Medication")
            .appFont(weight: .semibold)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newMed = Medication(
                            id: UUID(),
                            name: name,
                            dosage: dosage,
                            intervalHours: intervalHours,
                            description: description,
                            nextDose: Date().addingTimeInterval(Double(intervalHours) * 3600)
                        )
                        
                        onSave(newMed)
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                    .appFont(weight: .bold)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .appFont()
                }
            }
        }
    }
}

#Preview {
    CreateMedView { _ in }
        .environmentObject(MedStorage())
        .environmentObject(FontManager())
}
