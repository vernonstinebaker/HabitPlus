import Foundation

enum HabitType: Codable, Hashable {
    case oncePerDay
    case multipleTimesPerDay(count: Int)
}
