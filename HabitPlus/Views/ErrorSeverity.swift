import SwiftUI

enum ErrorSeverity {
    case low
    case medium
    case high

    var color: Color {
        switch self {
        case .low:
            .yellow
        case .medium:
            .orange
        case .high:
            .red
        }
    }

    var icon: String {
        switch self {
        case .low:
            "exclamationmark.triangle"
        case .medium:
            "exclamationmark.circle"
        case .high:
            "xmark.octagon"
        }
    }
}
