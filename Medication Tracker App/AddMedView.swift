//
//  AddMedView.swift
//  Medication Tracker App
//
//  Created by Nupur on 3/1/26.
//

import SwiftUI
import UserNotifications

//struct AddMedView: View {
//    @EnvironmentObject var fontManager: FontManager
    // testing only
//    let medication = Medication(
//        name: "Acetaminophen",
//        dosage: "500 mg",
//        intervalHours: 4,
//        description: "Pain reliever",
//        nextDose: Date(timeIntervalSinceNow: 1000)
//    )
    
//    var body: some View {
//        VStack(spacing: 20) {
//            Text(medication.name)
//                .appFont(weight: .bold)
//                .font(.largeTitle)
//            
//            Text("Dosage: \(medication.dosage)")
//                .appFont()
//            
//            Text(medication.med_description)
//                .appFont()
//                .multilineTextAlignment(.center)
//                .padding()
//            
//            Button("Take Now") {
//                scheduleNotification(for: medication)
//            }
//            .appFont(weight: .bold)
//            .buttonStyle(.borderedProminent)
//        }
//        .padding()
//        .navigationTitle("Add Medication")
//        .appFont(weight: .semibold)
//        .onAppear {
//            requestNotificationPermission()
//        }
//    }
    
    // request permission for notifications
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound,. badge]) {
            granted, error in
            if granted {
                print("Notifications allowed")
            }
            else if let error = error {
                print("Notification error:", error)
            }
        }
    }
    // schedule notification
    func scheduleNotification (for med: ActiveMedication) {
        let content = UNMutableNotificationContent()
        content.title = "Testing"
        content.body = "This is a notification"
        content.sound = UNNotificationSound.default
        
        // testing for 5 secs
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        
        // ... inside the scheduleLocalNotification function
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled successfully!")
            }
        }
    }
//}

//#Preview {
//    AddMedView()
//        .environmentObject(FontManager())
//}
