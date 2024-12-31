import SwiftUI

class ErrorHandler: ObservableObject {
    @Published var message: String?
    @Published var isShowing = false

    func show(_ error: Error) {
        message = error.localizedDescription
        isShowing = true
    }

    func show(_ message: String) {
        self.message = message
        isShowing = true
    }
}

struct ErrorAlert: ViewModifier {
    @ObservedObject var errorHandler: ErrorHandler

    func body(content: Content) -> some View {
        content
            .alert("Error", isPresented: $errorHandler.isShowing) {
                Button("OK") { errorHandler.isShowing = false }
            } message: {
                Text(errorHandler.message ?? "An unknown error occurred")
            }
    }
}

extension View {
    func errorAlert(errorHandler: ErrorHandler) -> some View {
        modifier(ErrorAlert(errorHandler: errorHandler))
    }
}
