//
//  NotificationManager.swift
//  BrewBeanChatApp
//
//  Created by Faizan Nabi on 08/12/2026.
//


import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}
    
    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            if !granted {
                print("User denied notification permissions.")
            }
        } catch {
            print("Notification permission error: \(error)")
        }
    }
    
    func scheduleNotification(title: String, body: String) {
       
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else {
                print("Cannot schedule: notifications not authorized.")
                return
            }
            
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Notification scheduling failed: \(error)")
                }
            }
        }
    }
}
