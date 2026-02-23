import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                UserDefaults.standard.set(granted, forKey: "notificationsGranted")
            }
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleNotifications(for item: WaitingItem) {
        let center = UNUserNotificationCenter.current()
        
        // Ensure we only schedule if we have permission
        let granted = UserDefaults.standard.bool(forKey: "notificationsGranted")
        guard granted else { return }
        
        let triggers: [(TimeInterval, String)] = [
            (1800, "⏳ \(item.name): Need or want? Be honest."),
            (7200, "🧹 \(item.name): Do you own something similar already?"),
            (43200, "💭 \(item.name): What's your stress level today? Emotional spending is real."),
            (86400, "⚖️ \(item.name): If you buy this — what are you NOT buying this month?"),
            (172800, "🔓 \(item.name): Time's up. Do you still feel the same spark?")
        ]
        
        for (index, triggerData) in triggers.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "Pulse Check"
            content.body = triggerData.1
            content.sound = .default
            content.categoryIdentifier = "PULSE_CHECK"
            
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: triggerData.0, repeats: false)
            let identifier = "\(item.id.uuidString)-\(index)"
            
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            center.add(request) { error in
                if let error = error {
                    print("Error scheduling notification \(identifier): \(error.localizedDescription)")
                }
            }
        }
    }
    
    func cancelNotifications(for item: WaitingItem) {
        let center = UNUserNotificationCenter.current()
        let identifiers = (0..<5).map { "\(item.id.uuidString)-\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    func scheduleRegretCheck(for item: WaitingItem) {
        // Only schedule if a decision was made
        guard let decisionDate = item.decisionMadeAt else { return }
        
        let center = UNUserNotificationCenter.current()
        let granted = UserDefaults.standard.bool(forKey: "notificationsGranted")
        guard granted else { return }
        
        // Calculate 7 days from decisionMadeAt
        let sevenDaysInSeconds: TimeInterval = 7 * 24 * 60 * 60
        let targetDate = decisionDate.addingTimeInterval(sevenDaysInSeconds)
        let timeFromNow = targetDate.timeIntervalSinceNow
        
        // Only schedule if the date is actually in the future
        guard timeFromNow > 0 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Purchase Check-in"
        content.body = "👋 Quick check — are you glad you bought \(item.name)?"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeFromNow, repeats: false)
        let identifier = "\(item.id.uuidString)-regret"
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling regret check \(identifier): \(error.localizedDescription)")
            }
        }
    }
}
