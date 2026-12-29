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
            .low
        case .habitCreationFailed, .habitUpdateFailed, .dataAccessFailed:
            .medium
        case .networkError, .persistenceError:
            .high
        }
    }

    var errorDescription: String? {
        switch self {
        case let .habitCreationFailed(message):
            "Failed to create habit: \(message)"
        case let .habitUpdateFailed(message):
            "Failed to update habit: \(message)"
        case let .dataAccessFailed(message):
            "Data access error: \(message)"
        case let .invalidInput(message):
            "Invalid input: \(message)"
        case let .networkError(message):
            "Network error: \(message)"
        case let .validationError(message):
            "Validation error: \(message)"
        case let .persistenceError(message):
            "Persistence error: \(message)"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .habitCreationFailed, .habitUpdateFailed:
            "Please try again. If the problem persists, restart the app."
        case .dataAccessFailed:
            "Please check your device's storage and permissions."
        case .invalidInput:
            "Please check your input and try again."
        case .networkError:
            "Please check your internet connection and try again."
        case .validationError:
            "Please ensure all required fields are filled correctly."
        case .persistenceError:
            "Please ensure your data is valid and try again."
        }
    }
}

@Observable @MainActor
class ErrorHandler {
    var message: String?
    var isShowing = false
    var recoveryMessage: String?
    private(set) var severity: ErrorSeverity = .medium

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
        recoveryMessage = nil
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
    @Bindable var errorHandler: ErrorHandler

    func body(content: Content) -> some View {
        content
            .alert("Error", isPresented: $errorHandler.isShowing) {
                Button("OK") { errorHandler.dismiss() }
            } message: {
                if let recovery = errorHandler.recoveryMessage {
                    Text("\(errorHandler.message ?? "An unknown error occurred")\n\n\(recovery)")
                } else {
                    Text(errorHandler.message ?? "An unknown error occurred")
                }
            }
    }
}

extension View {
    func errorAlert(errorHandler: ErrorHandler) -> some View {
        modifier(ErrorAlert(errorHandler: errorHandler))
    }
}
