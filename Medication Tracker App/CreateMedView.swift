//
//  CreateMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/23/26.
//

import SwiftUI
import SwiftData

struct CreateMedView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject var fontManager: FontManager
        
    @State private var name = ""
    
    // separated int and unit of dosage
    @State private var dosageAmountText: String = ""
    @State private var dosageUnit: String = "mg"
    let unitOptions: [String] = ["mg", "mL", "g", "pill(s)", "tablet(s)", "drop(s)", "spray(s)", "unit(s)"]
    
    @State private var ingredientInput = ""
    @State private var ingredients: [String] = []
    
    @State private var selectedTypes: Set<String> = []
    @State private var otherTypes: [String] = []
    @State private var otherTypeInput = ""
    
    @State private var intervalHours = 8
    @State private var description = ""
        
    let typeOptions = ["Pain", "Fever", "Cold", "Flu", "Allergy", "Sleep", "Digestive", "Vitamin", "Other"]
    
    var finalTypes: [String] {
        var types = Array(selectedTypes).filter { $0 != "Other" }
        types.append(contentsOf: otherTypes)
        return types
    }
    
    var calculatedMaxDose: Int {
        guard intervalHours > 0 else { return 0 }
        return 24 / intervalHours
    }
    
    var calculatedMaxUnit: Int {
        let amount = Int(dosageAmountText) ?? 0
        return calculatedMaxDose * amount
    }
    
    var dosageAmount: Int {
        Int(dosageAmountText) ?? 0
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Medication Details").appFont(weight: .semibold)) {
                    TextField("Name", text: $name).appFont()
                    
                    HStack {
                        TextField("Amount", text: $dosageAmountText)
                            .keyboardType(.numberPad)
                            .appFont()
                        Picker("Unit", selection: $dosageUnit) {
                            ForEach(unitOptions, id: \.self) { unit in
                                Text(unit).tag(unit)
                            }.appFont()
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Stepper("Every \(intervalHours) hours",
                            value: $intervalHours,
                            in: 1...24).appFont()
                    
                    TextField("Description (optional)", text: $description).appFont()
                }
                
                Section(header: Text("Active Ingredients").appFont(weight: .semibold)) {
                    HStack {
                        TextField("Add ingredients (e.g. Ibuprofen", text: $ingredientInput).appFont()
                        Button {
                            let trimmed = ingredientInput.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty && !ingredients.contains(trimmed) {
                                ingredients.append(trimmed)
                                ingredientInput = ""
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.accentColor)
                                .font(.title3)
                        }
                        .buttonStyle(.plain)
                        .disabled(ingredientInput.trimmingCharacters(in: .whitespaces).isEmpty)
                        .appFont(weight: .semibold)
                    }
                    
                    if !ingredients.isEmpty {
                        ForEach(ingredients, id: \.self) { ingredient in
                            HStack {
                                Text(ingredient).appFont()
                                Spacer()
                                Button {
                                    ingredients.removeAll { $0 == ingredient }
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                Section(header: Text("Type").appFont(weight: .semibold)) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 10) {
                        ForEach(typeOptions, id: \.self) { option in
                            let isSelected = selectedTypes.contains(option)
                            Button {
                                if option == "Other" {
                                    if selectedTypes.contains("Other") {
                                        selectedTypes.remove("Other")
                                        otherTypes = []
                                        otherTypeInput = ""
                                    } else {
                                        selectedTypes.insert("Other")
                                    }
                                } else {
                                    if isSelected {
                                        selectedTypes.remove(option)
                                    } else {
                                        selectedTypes.insert(option)
                                    }
                                }
                            } label: {
                                Text(option)
                                    .appFont()
                                    .multilineTextAlignment(.center)
                                    .lineLimit(nil)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(
                                                isSelected
                                                ? Color.accentColor.opacity(0.25)
                                                : (colorScheme == .dark
                                                   ? Color(.secondarySystemBackground)
                                                   : Color(.systemGray6))
                                            )
                                    )
                                    .foregroundColor(isSelected ? Color.accentColor : .primary)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(
                                                isSelected
                                                ? Color.accentColor
                                                : (colorScheme == .dark
                                                   ? Color.white.opacity(0.20)
                                                   : Color.gray.opacity(0.30)),
                                                lineWidth: 1
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                            
                        }
                    }
                    .padding(.vertical, 4)
                    
                    if selectedTypes.contains("Other") {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                TextField("Enter Custom Type", text: $otherTypeInput)
                                    .appFont()
                                Button {
                                    let trimmed = otherTypeInput.trimmingCharacters(in: .whitespaces)
                                    if !trimmed.isEmpty && !otherTypes.contains(trimmed){
                                        withAnimation(.easeInOut) {
                                            otherTypes.append(trimmed)
                                        }
                                        otherTypeInput = ""
                                    }
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.accentColor)
                                        .font(.title3)
                                }
                                .disabled(otherTypeInput.trimmingCharacters(in: .whitespaces).isEmpty)
                                .appFont(weight: .semibold)
                            }
                        }
                        if !otherTypes.isEmpty {
//                            ScrollView(.horizontal, showsIndicators: false) {
                                StackLayout(spacing: 8) {
                                    ForEach(otherTypes, id: \.self) { custom in
                                        HStack(spacing: 4) {
                                            Text(custom).appFont()
                                            Spacer()
                                            Button {
                                                withAnimation(.easeInOut) {
                                                    otherTypes.removeAll { $0 == custom }
                                                }
                                            } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.red)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(
                                                    Color.accentColor.opacity(0.25)
                                                )
                                        )
                                        .foregroundColor(Color.accentColor)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(
                                                    Color.accentColor,
                                                    lineWidth: 1
                                                )
                                        )
                                    }
                                }
                                .padding(.vertical, 4)
//                            }
                        }
                    }
                }
            }
            .navigationTitle("Create Medication")
            .appFont(weight: .semibold)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        print("Before Save")
                        let dosageString = "\(dosageAmount) \(dosageUnit)"
                        print("dosageString \(dosageString)")
                        
                        let newMed = UserMedication(
                            name: name,
                            ingredient: ingredients,
                            type: finalTypes,
                            dosage: dosageString,
                            intervalHours: intervalHours,
                            maxDose: calculatedMaxDose,
                            maxUnit: calculatedMaxUnit,
                            med_description: description,
                            nextDose: nil,
                        )
                        context.insert(newMed)
                        
                        do {
                            try context.save()
                            print("Saved: \(newMed.name)")
                        } catch {
                            print("Save failed: \(error)")
                        }
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosageAmount == 0)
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
    CreateMedView()
        .environmentObject(FontManager())
}
