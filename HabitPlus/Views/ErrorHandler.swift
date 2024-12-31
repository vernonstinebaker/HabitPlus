import SwiftUI

enum AppError: LocalizedError {
    case habitCreationFailed(String)
    case habitUpdateFailed(String)
    case dataAccessFailed(String)
    case invalidInput(String)
    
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
        }
    }
}

class ErrorHandler: ObservableObject {
    @Published var message: String?
    @Published var isShowing = false
    @Published var recoveryMessage: String?
    
    func show(_ error: Error) {
        if let appError = error as? AppError {
            message = appError.errorDescription
            recoveryMessage = appError.recoverySuggestion
        } else {
            message = error.localizedDescription
            recoveryMessage = nil
        }
        isShowing = true
    }
    
    func show(_ message: String) {
        self.message = message
        self.recoveryMessage = nil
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
                    Text(errorHandler.message ?? "An unknown error occurred")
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
