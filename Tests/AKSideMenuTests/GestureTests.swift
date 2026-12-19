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

        @Test(arguments: [(Side.left, 30.0), (.right, -30.0)])
        func aShortPanReportsTheHideForTheMenuItRevealed(_ side: Side, translationX: CGFloat) async {
            let harness = SideMenuHarness()

            harness.pan(through: [translationX]) // under the 60 pt open threshold: the content snaps back
            await settle()

            #expect(harness.delegate.events == ["willShow \(side)", "willHide \(side)", "didHide \(side)"])
            #expect(harness.visibleSides.isEmpty)
        }

        /// Every menu that gets willShow ends with didShow or a hide, even when the pan crosses to the other menu.
        @Test(arguments: [(first: Side.left, second: Side.right, path: [30.0, -200.0]), (.right, .left, [-30.0, 200.0])])
        func aPanThatCrossesToTheOtherMenuHidesTheFirstAndShowsTheSecond(first: Side, second: Side, path: [CGFloat]) async {
            let harness = SideMenuHarness()

            harness.pan(through: path)
            await settle()

            #expect(harness.delegate.events == ["willShow \(first)", "willHide \(first)", "didHide \(first)", "willShow \(second)", "didShow \(second)"])
            #expect(harness.visibleSides == [second])
        }

        @Test
        func aPanTowardASideWithNoMenuSendsNoCallbacks() async {
            let harness = SideMenuHarness(sides: [.left])

            harness.pan(through: [-30]) // toward the missing right menu: the content snaps back
            await settle()

            #expect(harness.delegate.events.isEmpty)
        }

        @Test(arguments: [(Side.left, -320.0), (.right, 320.0)])
        func draggingAnOpenMenuPastTheEdgeAndBackKeepsItShownWithoutANewDidShow(_ side: Side, translationX: CGFloat) async {
            let harness = SideMenuHarness(sides: [side])
            harness.present(side)
            await settle()
            harness.delegate.events.removeAll()

            // Without lifting the finger: past the closed position (there is no menu on the other side), then back open.
            harness.pan(through: [translationX, -translationX / 2])
            await settle()

            #expect(harness.visibleSides == [side])
            #expect(harness.delegate.events.isEmpty) // the menu never closed
        }

        @Test(arguments: [(Side.left, -320.0), (.right, 320.0)])
        func draggingAnOpenMenuClosedPastTheEdgeHidesIt(_ side: Side, translationX: CGFloat) async {
            let harness = SideMenuHarness(sides: [side])
            harness.present(side)
            await settle()
            harness.menu(side).events.removeAll()

            // Drag the open content all the way back, past x = 0 (there is no menu on the other side), and release.
            harness.pan(through: [translationX])
            await settle()

            #expect(!harness.sideMenu.visible)
            #expect(harness.visibleSides.isEmpty)
            #expect(harness.menu(side).events == ["willDisappear", "didDisappear"])

            // Opening it again is a new show.
            harness.delegate.events.removeAll()
            harness.present(side)
            await settle()
            #expect(harness.delegate.events == ["willShow \(side)", "didShow \(side)"])
        }
    }
}
