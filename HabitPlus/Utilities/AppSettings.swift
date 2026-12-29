import Foundation
import Observation
import SwiftUI

enum AppearancePreference: String, CaseIterable, Identifiable, Equatable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum FirstWeekdayPreference: String, CaseIterable, Identifiable, Equatable, Sendable {
    case system
    case sunday
    case monday

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: "System Default"
        case .sunday: "Sunday"
        case .monday: "Monday"
        }
    }

    func configuredCalendar(base: Calendar = .current) -> Calendar {
        var calendar = base
        switch self {
        case .system:
            break
        case .sunday:
            calendar.firstWeekday = 1
        case .monday:
            calendar.firstWeekday = 2
        }
        return calendar
    }
}

@MainActor
@Observable
final class AppSettings {
    static let appearanceKey = "habitplus.appearance"
    static let firstWeekdayKey = "habitplus.firstWeekday"

    private let defaults: UserDefaults

    var appearance: AppearancePreference {
        didSet {
            defaults.set(appearance.rawValue, forKey: Self.appearanceKey)
        }
    }

    var firstWeekday: FirstWeekdayPreference {
        didSet {
            defaults.set(firstWeekday.rawValue, forKey: Self.firstWeekdayKey)
            recomputeDateUtils()
        }
    }

    private(set) var dateUtils: DateUtils

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let storedAppearance = defaults.string(forKey: Self.appearanceKey)
            .flatMap(AppearancePreference.init(rawValue:)) ?? .system
        let storedWeekday = defaults.string(forKey: Self.firstWeekdayKey)
            .flatMap(FirstWeekdayPreference.init(rawValue:)) ?? .system
        appearance = storedAppearance
        firstWeekday = storedWeekday
        dateUtils = DateUtils(calendar: storedWeekday.configuredCalendar())
    }

    var preferredColorScheme: ColorScheme? {
        appearance.colorScheme
    }

    var calendar: Calendar {
        dateUtils.calendar
    }

    private func recomputeDateUtils() {
        dateUtils = DateUtils(calendar: firstWeekday.configuredCalendar())
    }
}
