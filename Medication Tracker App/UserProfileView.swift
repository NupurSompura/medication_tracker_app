//
//  UserProfileView.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 2/28/26.
//

import SwiftUI

struct UserProfileView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("This will be the User Profile Screen")
                    .font(Font.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)
            }
            .navigationTitle("User Profile")
        }
    }
}

#Preview {
    UserProfileView()
}
