@testable import AKSideMenu
import Testing
import UIKit

extension AKSideMenuTests {
    /// Opening and closing the menus by dragging the content.
    @MainActor
    struct Gestures {
        @Test(arguments: [(Side.left, 200.0), (.right, -200.0)])
        func aPanPastTheThresholdOpensTheMenuOnThatSide(_ side: Side, translationX: CGFloat) async {
            let harness = SideMenuHarness()

            harness.pan(through: [translationX])
            await settle()

            #expect(harness.visibleSides == [side])
            #expect(harness.delegate.events.last == "didShow \(side)")
        }

        @Test
        func shortPansDoNotSendDisappearanceToAMenuThatNeverOpened() async {
            let harness = SideMenuHarness(sides: [.left])
            let menu = harness.menu(.left)
            #expect(menu.events == ["willAppear", "didAppear"]) // the menu's view is on screen from launch
            menu.events.removeAll()

            // Two drags of 30 pt, under the 60 pt open threshold: the content snaps back each time.
            for _ in 0 ..< 2 {
                harness.pan(through: [30])
                await settle()
            }

            #expect(menu.events.isEmpty)
            #expect(harness.visibleSides.isEmpty)

            // A menu that really opened still gets its disappearance when it closes.
            harness.present(.left)
            await settle()
            harness.sideMenu.hideMenuViewController()
            await settle()
            #expect(menu.events == ["willAppear", "didAppear", "willDisappear", "didDisappear"])
        }

        @Test
        func draggingAnOpenMenuClosedPastTheEdgeSendsDisappearance() async {
            let harness = SideMenuHarness(sides: [.left])
            harness.present(.left)
            await settle()
            harness.menu(.left).events.removeAll()

            // Drag the open content all the way left, past x = 0 (there is no right menu), and release.
            harness.pan(through: [-320])
            await settle()

            #expect(harness.visibleSides.isEmpty)
            #expect(harness.menu(.left).events == ["willDisappear", "didDisappear"])
        }
    }
}
