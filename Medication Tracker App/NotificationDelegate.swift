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
        let userInfo = response.notification.request.content.userInfo
//        print("User tapped notification: \(response.notification.request.identifier)")
        let medID = userInfo["medID"] as? String
        let medName = response.notification.request.content.title.replacingOccurrences(of: "Take", with: "")
        
        switch response.actionIdentifier {
        case "SNOOZE":
            if let medID = medID {
                NotificationManager.scheduleSnoozeNotification(for: medID, medName: medName)
                print("Snoozed notification for \(medName)")
            }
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

extension Notification.Name {
    static let TapMedicationNotification = Notification.Name("TapMedicationNotification")
}

