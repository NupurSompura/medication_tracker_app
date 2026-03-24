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
    
    let onSave: (Medication) -> Void
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var intervalHours = 8
    @State private var description = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Medication Details")) {
                    TextField("Name", text: $name)
                    TextField("Dosage (e.g. 200mg)", text: $dosage)
                    
                    Stepper("Every \(intervalHours) hours",
                            value: $intervalHours,
                            in: 1...24)
                    
                    TextField("Description (optional)", text: $description)
                }
            }
            .navigationTitle("Add Medication")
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
                        // For now, this just closes the screen.
                        // No storage, no saving.
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    CreateMedView { _ in }
        .environmentObject(MedStorage())
}
