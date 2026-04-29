//
//  UserProfileView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

// User profile screen showing name, email, age, and gender
// Supports inline editing using @AppStorage so values persist automatically
// Planned for future use
struct UserProfileView: View {
    @EnvironmentObject var fontManager: FontManager
    
    // Persisted profile fields
    @AppStorage("name") private var name = ""
    @AppStorage("email") private var email = ""
    @AppStorage("age") private var age = 21
    @AppStorage("gender") private var gender = ""
    
    // Toggles between read‑only and editable mode
    @State private var isEditing = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Personal Info
                Section(header: Text("Personal Information").appFont(weight: .semibold)) {
                    // User Name
                    HStack {
                        Text("Name").appFont()
                        Spacer()
                        if isEditing {
                            TextField("Name", text: $name)
                                .appFont()
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.trailing)
                        } else {
                            Text(name).appFont().foregroundColor(.secondary)
                        }
                    }
                    // Email
                    HStack {
                        Text("Email")
                            .appFont()
                        Spacer()
                        if isEditing {
                            TextField("Email", text: $email)
                                .appFont()
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.trailing)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        } else {
                            Text(email).appFont().foregroundColor(.secondary)
                        }
                    }
                    // Age
                    HStack {
                        Text("Age")
                            .appFont()
                        Spacer()
                        if isEditing {
                            Stepper("\(age)", value: $age, in: 1...120)
                                .appFont()
                                .foregroundColor(.secondary)
                        } else {
                            Text("\(age)").appFont().foregroundColor(.secondary)
                        }
                    }
                    // Gender
                    HStack {
                        Text("Gender")
                            .appFont()
                        Spacer()
                        if isEditing {
                            TextField("Gender", text: $gender)
                                .appFont()
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.trailing)
                        } else {
                            Text(gender).appFont().foregroundColor(.secondary)
                        }
                    }
                    
                }
                // Disclaimer Section
                Section(header: Text("Disclaimer")) {
                    Text("This app is for personal organization only and does not replace professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider with any questions about your medications.")
                        .appFont()
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

            }
            .navigationTitle("User Profile")
            .appFont(weight: .semibold)
            // Edit and Done Button
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .appFont(weight: .semibold)
                }
            }
        }
    }
}

#Preview {
    UserProfileView()
        .environmentObject(FontManager())
}
