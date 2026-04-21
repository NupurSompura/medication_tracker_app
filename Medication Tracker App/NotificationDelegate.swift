//
//  NotificationDelegate.swift
//  Medication Tracker App
//
//  Created by Francis  Espiritu  on 4/2/26.
//
import UserNotifications

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    // show banner and sound when app is opened
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
            completionHandler([.banner, .sound, .badge])
        }
    
    // handle notification banner
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("User tapped notification: \(response.notification.request.identifier)")
        if let medID = response.notification.request.content.userInfo["medID"] as? String {
            DispatchQueue.main.async {
                NotificationCenter.default.post(
                    name: .TapMedicationNotification,
                    object: nil,
                    userInfo: ["medID": medID]
                )
            }
        }
        completionHandler()
    }
}

extension Notification.Name {
    static let TapMedicationNotification = Notification.Name("TapMedicationNotification")
}

