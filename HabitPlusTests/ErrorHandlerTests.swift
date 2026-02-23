import XCTest
@testable import HabitPlus

@MainActor
final class ErrorHandlerTests: XCTestCase {
    var errorHandler: ErrorHandler!
    
    override func setUp() {
        errorHandler = ErrorHandler()
    }
    
    override func tearDown() {
        errorHandler = nil
    }
    
    func testNetworkError() {
        let error = AppError.networkError("Connection timed out")
        errorHandler.show(error)
        
        XCTAssertEqual(errorHandler.message, "Network error: Connection timed out")
        XCTAssertEqual(errorHandler.recoveryMessage, "Please check your internet connection and try again.")
    }
    
    func testValidationError() {
        let error = AppError.validationError("Name cannot be empty")
        errorHandler.show(error)
        
        XCTAssertEqual(errorHandler.message, "Validation error: Name cannot be empty")
        XCTAssertEqual(errorHandler.recoveryMessage, "Please ensure all required fields are filled correctly.")
    }
    
    func testPersistenceError() {
        let error = AppError.persistenceError("Failed to save data")
        errorHandler.show(error)
        
        XCTAssertEqual(errorHandler.message, "Persistence error: Failed to save data")
        XCTAssertEqual(errorHandler.recoveryMessage, "Please ensure your data is valid and try again.")
    }
    
    func testUnknownError() {
        let error = NSError(domain: "Test", code: 123, userInfo: nil)
        errorHandler.show(error)
        
        XCTAssertEqual(errorHandler.message, "The operation couldn’t be completed. (Test error 123.)")
        XCTAssertNil(errorHandler.recoveryMessage)
    }
}
