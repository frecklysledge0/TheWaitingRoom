import Foundation
import SwiftData

enum ItemStatus: String, Codable {
    case waiting, approved, won
}

@Model
class WaitingItem {
    var id: UUID
    var name: String
    var price: Double
    var imageData: Data?
    var addedAt: Date
    var statusRaw: String  // "waiting", "approved", "won"
    var reflectionLocation: String?
    var reflectionFrequency: String?
    var reflectionAlignment: String?
    var reflectionAnsweredAt: Date?
    var decisionMadeAt: Date?
    var regretRating: Int?  // 1=glad, 2=neutral, 3=regret — filled 7 days post-approval

    init(name: String, price: Double) {
        self.id = UUID()
        self.name = name
        self.price = price
        self.addedAt = Date()
        self.statusRaw = "waiting"
    }

    var status: ItemStatus {
        get { ItemStatus(rawValue: statusRaw) ?? .waiting }
        set { statusRaw = newValue.rawValue }
    }

    var hoursUntilUnlock: Double {
        let unlockDate = addedAt.addingTimeInterval(48 * 3600)
        let hoursLeft = unlockDate.timeIntervalSinceNow / 3600
        return max(0, hoursLeft)
    }

    var isUnlocked: Bool {
        return hoursUntilUnlock == 0
    }

    var priceInHours: Double {
        let wage = UserDefaults.standard.double(forKey: "hourlyWage")
        return price / (wage > 0 ? wage : 25.0)
    }

    var opportunityCost10yr: Double {
        return price * pow(1.07, 10)
    }
}
