//
//  UserProfileView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct UserProfileView: View {
    @AppStorage("name") private var name = ""
    @AppStorage("email") private var email = ""
    @AppStorage("age") private var age = 25
    @AppStorage("gender") private var gender = "Male"
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Personal Information")) {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(name)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Email")
                        Spacer()
                        Text(email)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Age")
                        Spacer()
                        Text("\(age)")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Gender")
                        Spacer()
                        Text(gender)
                            .foregroundColor(.secondary)
                    }
                    
                }
                Section(header: Text("Disclaimer")) {
                    Text("This app is for personal organization only and does not replace professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider with any questions about your medications.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

            }
            .navigationTitle("User Profile")
        }
    }
}

#Preview {
    UserProfileView()
}
