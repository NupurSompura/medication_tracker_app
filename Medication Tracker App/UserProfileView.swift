//
//  UserProfileView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct UserProfileView: View {
    @EnvironmentObject var fontManager: FontManager
    
    @AppStorage("name") private var name = ""
    @AppStorage("email") private var email = ""
    @AppStorage("age") private var age = 21
    @AppStorage("gender") private var gender = ""
    
    @State private var isEditing = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Personal Information").appFont(weight: .semibold)) {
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
