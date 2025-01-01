import SwiftUI

enum AppError: LocalizedError {
    case habitCreationFailed(String)
    case habitUpdateFailed(String)
    case dataAccessFailed(String)
    case invalidInput(String)
    case networkError(String)
    case validationError(String)
    case persistenceError(String)
    
    var severity: ErrorSeverity {
        switch self {
        case .invalidInput, .validationError:
            return .low
        case .habitCreationFailed, .habitUpdateFailed, .dataAccessFailed:
            return .medium
        case .networkError, .persistenceError:
            return .high
        }
    }
    
    var errorDescription: String? {
        switch self {
        case .habitCreationFailed(let message):
            return "Failed to create habit: \(message)"
        case .habitUpdateFailed(let message):
            return "Failed to update habit: \(message)"
        case .dataAccessFailed(let message):
            return "Data access error: \(message)"
        case .invalidInput(let message):
            return "Invalid input: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .validationError(let message):
            return "Validation error: \(message)"
        case .persistenceError(let message):
            return "Persistence error: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .habitCreationFailed, .habitUpdateFailed:
            return "Please try again. If the problem persists, restart the app."
        case .dataAccessFailed:
            return "Please check your device's storage and permissions."
        case .invalidInput:
            return "Please check your input and try again."
        case .networkError:
            return "Please check your internet connection and try again."
        case .validationError:
            return "Please ensure all required fields are filled correctly."
        case .persistenceError:
            return "Please ensure your data is valid and try again."
        }
    }
}

class ErrorHandler: ObservableObject {
    @Published var message: String?
    @Published var isShowing = false
    @Published var recoveryMessage: String?
    @Published private(set) var severity: ErrorSeverity = .medium
    
    func show(_ error: Error) {
        if let appError = error as? AppError {
            message = appError.errorDescription
            recoveryMessage = appError.recoverySuggestion
            severity = appError.severity
        } else {
            message = error.localizedDescription
            recoveryMessage = nil
            severity = .medium
        }
        isShowing = true
    }
    
    func show(_ message: String, severity: ErrorSeverity = .medium) {
        self.message = message
        self.recoveryMessage = nil
        self.severity = severity
        isShowing = true
    }
    
    func dismiss() {
        isShowing = false
        message = nil
        recoveryMessage = nil
    }
}

struct ErrorAlert: ViewModifier {
    @ObservedObject var errorHandler: ErrorHandler

    func body(content: Content) -> some View {
        content
            .alert("Error", isPresented: $errorHandler.isShowing) {
                Button("OK") { errorHandler.dismiss() }
            } message: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: errorHandler.severity.icon)
                            .foregroundColor(errorHandler.severity.color)
                        Text(errorHandler.message ?? "An unknown error occurred")
                    }
                    if let recovery = errorHandler.recoveryMessage {
                        Text(recovery)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
    }
}

extension View {
    func errorAlert(errorHandler: ErrorHandler) -> some View {
        modifier(ErrorAlert(errorHandler: errorHandler))
    }
}

