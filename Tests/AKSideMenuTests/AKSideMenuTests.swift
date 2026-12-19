import Testing
import UIKit

/// Every side menu test, one suite per behavior in the other files.
///
/// UIKit animations are off, so an animation's completion is queued on the main queue instead of
/// firing after a real delay: `await settle()` runs it. The tests share that global switch, so
/// they run one at a time.
@MainActor
@Suite(.serialized, .animationsDisabled)
struct AKSideMenuTests {}

/// Turns UIKit animations off around each test, and back on after it.
struct AnimationsDisabledTrait: TestTrait, SuiteTrait, TestScoping {
    var isRecursive: Bool { true }

    func provideScope(for _: Test, testCase _: Test.Case?, performing function: @Sendable () async throws -> Void) async throws {
        await MainActor.run { UIView.setAnimationsEnabled(false) }
        do {
            try await function()
        } catch {
            await MainActor.run { UIView.setAnimationsEnabled(true) }
            throw error
        }
        await MainActor.run { UIView.setAnimationsEnabled(true) }
    }
}

extension Trait where Self == AnimationsDisabledTrait {
    static var animationsDisabled: Self { Self() }
}

/// Runs everything already queued on the main queue, such as the completions of the animations
/// started so far. The queue is first in, first out, so this does not depend on timing.
@MainActor
func settle() async {
    await withCheckedContinuation { continuation in
        DispatchQueue.main.async { continuation.resume() }
    }
}
