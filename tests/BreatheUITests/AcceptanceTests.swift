import XCTest

/// Проверка основного пользовательского сценария на настоящем iOS Simulator.
final class AcceptanceTests: XCTestCase {
    @MainActor
    func testCreateModeRejectEmptyNameCompleteSessionAndRestoreHistory() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.activate()

        XCTAssertTrue(card("Успокоение", in: app).waitForExistence(timeout: 15))
        XCTAssertTrue(card("Сон 4-7-8", in: app).exists)
        capture("01-modes")

        app.buttons["Новый режим"].tap()
        let save = app.buttons["Сохранить"]
        XCTAssertTrue(save.waitForExistence(timeout: 10))
        save.tap()
        let error = app.staticTexts["Введите название режима"]
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        XCTAssertTrue(save.exists)
        capture("05-error-empty-name")

        // В редакторе по умолчанию 3 минуты. Оставляем этот допустимый режим,
        // чтобы проверить полный проход, не полагаясь на локализацию Stepper.
        let name = app.textFields.firstMatch
        XCTAssertTrue(name.exists)
        name.tap()
        name.typeText("Morning")
        XCTAssertFalse(error.exists)
        save.tap()
        let morning = card("Morning", in: app)
        XCTAssertTrue(morning.waitForExistence(timeout: 10))
        morning.tap()
        let start = app.buttons["Старт"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        start.tap()
        let pause = app.buttons["Пауза"]
        XCTAssertTrue(pause.waitForExistence(timeout: 5))
        capture("02-breathing")
        pause.tap()
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()

        // Ожидаем честное завершение 3-минутной сессии на симуляторе.
        XCTAssertTrue(app.staticTexts["Готово"].waitForExistence(timeout: 240))
        capture("03-finished")

        let history = app.tabBars.buttons["История"]
        XCTAssertTrue(history.waitForExistence(timeout: 10))
        history.tap()
        XCTAssertTrue(app.staticTexts["Morning"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["3 мин"].firstMatch.exists)
        capture("04-history")

        app.terminate()
        app.activate()
        XCTAssertTrue(card("Morning", in: app).waitForExistence(timeout: 15))
        app.tabBars.buttons["История"].tap()
        XCTAssertTrue(app.staticTexts["Morning"].waitForExistence(timeout: 10))
    }

    @MainActor
    private func card(_ title: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", title)).firstMatch
    }

    @MainActor
    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
