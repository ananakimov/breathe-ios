import Testing
@testable import Breathe

/// Ключевое правило: какой режим можно сохранить.
struct ModeRulesTests {
    private func draft(name: String = "Утро",
                       phases: [Phase] = [Phase(kind: .inhale, seconds: 4), Phase(kind: .exhale, seconds: 4)],
                       minutes: Int = 3) -> BreathMode {
        BreathMode(name: name, goal: "", icon: "sparkles", phases: phases, minutes: minutes)
    }

    @Test func validModeIsAcceptedAndNameTrimmed() throws {
        let mode = try ModeRules.validate(draft(name: "  Утро  ")).get()
        #expect(mode.name == "Утро")
    }

    @Test func emptyNameIsRejected() {
        #expect(ModeRules.validate(draft(name: "")) == .failure(.emptyName))
    }

    @Test func nameOfSpacesIsRejected() {
        #expect(ModeRules.validate(draft(name: "   ")) == .failure(.emptyName))
    }

    @Test func nameOfMaxLengthIsAccepted() {
        let name = String(repeating: "а", count: ModeRules.maxNameLength)
        #expect((try? ModeRules.validate(draft(name: name)).get()) != nil)
    }

    @Test func tooLongNameIsRejected() {
        let name = String(repeating: "а", count: ModeRules.maxNameLength + 1)
        #expect(ModeRules.validate(draft(name: name)) == .failure(.nameTooLong))
    }

    @Test func modeWithoutPhasesIsRejected() {
        #expect(ModeRules.validate(draft(phases: [])) == .failure(.noPhases))
    }

    @Test func phaseOutOfRangeIsRejected() {
        let phases = [Phase(kind: .inhale, seconds: 0)]
        #expect(ModeRules.validate(draft(phases: phases)) == .failure(.invalidDuration))
    }

    @Test func sessionLengthOutOfRangeIsRejected() {
        #expect(ModeRules.validate(draft(minutes: 31)) == .failure(.invalidDuration))
    }

    @Test func builtInModesPassTheRules() {
        for mode in BreathMode.defaults {
            #expect((try? ModeRules.validate(mode).get()) != nil)
        }
    }
}
