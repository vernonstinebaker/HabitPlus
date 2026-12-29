import Foundation
@testable import HabitPlus
import Testing

@Suite("ErrorHandler Tests")
@MainActor
struct ErrorHandlerTests {
    private let errorHandler = ErrorHandler()

    @Test("Formats AppError messages, recovery suggestions, and severities", arguments: [
        (
            AppError.networkError("Connection timed out"),
            "Network error: Connection timed out",
            "Please check your internet connection and try again.",
            ErrorSeverity.high
        ),
        (
            AppError.validationError("Name cannot be empty"),
            "Validation error: Name cannot be empty",
            "Please ensure all required fields are filled correctly.",
            ErrorSeverity.low
        ),
        (
            AppError.persistenceError("Failed to save data"),
            "Persistence error: Failed to save data",
            "Please ensure your data is valid and try again.",
            ErrorSeverity.high
        )
    ])
    func appErrors(
        error: AppError,
        expectedMessage: String,
        expectedRecovery: String,
        expectedSeverity: ErrorSeverity
    ) {
        errorHandler.show(error)
        #expect(errorHandler.isShowing)
        #expect(errorHandler.message == expectedMessage)
        #expect(errorHandler.recoveryMessage == expectedRecovery)
        #expect(errorHandler.severity == expectedSeverity)
    }

    @Test("Formats unknown NSError without recovery suggestion")
    func unknownError() {
        let error = NSError(domain: "Test", code: 123, userInfo: nil)
        errorHandler.show(error)
        #expect(errorHandler.isShowing)
        #expect(errorHandler.message == "The operation couldn\u{2019}t be completed. (Test error 123.)")
        #expect(errorHandler.recoveryMessage == nil)
    }

    @Test("Dismiss clears visible error state")
    func dismissClearsState() {
        errorHandler.show("Temporary error", severity: .low)
        errorHandler.dismiss()
        #expect(!errorHandler.isShowing)
        #expect(errorHandler.message == nil)
        #expect(errorHandler.recoveryMessage == nil)
    }
}
