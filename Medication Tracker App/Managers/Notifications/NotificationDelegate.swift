//
//  NotificationDelegate.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 4/2/26.
//
import UserNotifications

// Handles how the app responds to incoming notifications
// both when the app is in the foreground and during user actions
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    // Shared singleton instance used by the entire app
    static let shared = NotificationDelegate()
    
    // Foreground notification handling
    // show banner and sound when app is opened
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
            completionHandler([.banner, .sound, .badge])
        }
    
    // handle notification banner
    // Called when the user taps a notification or one of its actions
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
//        print("User tapped notification: \(response.notification.request.identifier)")
        let medID = userInfo["medID"] as? String
        // Extract medication name from title Ex. Advil -> Take Advil
        let medName = response.notification.request.content.title.replacingOccurrences(of: "Take", with: "")
        
        // User taps snooze on notification
        switch response.actionIdentifier {
        case "SNOOZE":
            if let medID = medID {
                NotificationManager.scheduleSnoozeNotification(for: medID, medName: medName)
                print("Snoozed notification for \(medName)")
            }
        // Default tap on the notification banner
        default:
            if let medID = medID {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(
                        name: .TapMedicationNotification,
                        object: nil,
                        userInfo: ["medID": medID]
                    )
                }
            }
        }
        completionHandler()
    }
}

// Custom NotificationCenter event used to tell the UI that the notification was tapped

extension Notification.Name {
    static let TapMedicationNotification = Notification.Name("TapMedicationNotification")
}

