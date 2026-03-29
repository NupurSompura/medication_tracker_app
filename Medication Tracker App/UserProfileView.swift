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
    @AppStorage("age") private var age = 25
    @AppStorage("gender") private var gender = "Male"
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Personal Information").appFont(weight: .semibold)) {
                    HStack {
                        Text("Name")
                            .appFont()
                        Spacer()
                        Text(name)
                            .appFont()
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Email")
                            .appFont()
                        Spacer()
                        Text(email)
                            .appFont()
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Age")
                            .appFont()
                        Spacer()
                        Text("\(age)")
                            .appFont()
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Gender")
                            .appFont()
                        Spacer()
                        Text(gender)
                            .appFont()
                            .foregroundColor(.secondary)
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
        }
    }
}

#Preview {
    UserProfileView()
        .environmentObject(FontManager())
}
