import SwiftUI

enum ErrorSeverity {
    case low
    case medium
    case high
    
    var color: Color {
        switch self {
        case .low:
            return .yellow
        case .medium:
            return .orange
        case .high:
            return .red
        }
    }
    
    var icon: String {
        switch self {
        case .low:
            return "exclamationmark.triangle"
        case .medium:
            return "exclamationmark.circle"
        case .high:
            return "xmark.octagon"
        }
    }
}

