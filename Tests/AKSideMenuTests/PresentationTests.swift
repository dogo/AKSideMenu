@testable import AKSideMenu
import Testing
import UIKit

extension AKSideMenuTests {
    /// Showing and hiding the menus from code.
    @MainActor
    struct Presentation {
        @Test(arguments: Side.allCases)
        func presentingAMenuShowsOnlyThatSide(_ side: Side) async {
            let harness = SideMenuHarness()

            harness.present(side)
            await settle()

            #expect(harness.sideMenu.visible)
            #expect(harness.visibleSides == [side])
            #expect(harness.delegate.events == ["willShow \(side)", "didShow \(side)"])
        }

        @Test(arguments: Side.allCases)
        func hidingAMenuHidesIt(_ side: Side) async {
            let harness = SideMenuHarness()
            harness.present(side)
            await settle()
            harness.delegate.events.removeAll()

            harness.sideMenu.hideMenuViewController()
            await settle()

            #expect(!harness.sideMenu.visible)
            #expect(harness.visibleSides.isEmpty)
            #expect(harness.delegate.events == ["willHide \(side)", "didHide \(side)"])
        }

        @Test
        func switchingSidesKeepsOnlyTheShownSideVisible() async {
            let harness = SideMenuHarness()

            for side in [Side.left, .right, .left] {
                harness.present(side)
                await settle()
                #expect(harness.visibleSides == [side])
            }

            #expect(harness.delegate.events.filter { $0.hasPrefix("didShow") } == ["didShow left", "didShow right", "didShow left"])
        }

        @Test(arguments: Side.allCases)
        func hidingFromTheDidShowCallbackLeavesTheMenuHidden(_ side: Side) async {
            let harness = SideMenuHarness()
            harness.delegate.onDidShow = { $0.hideMenuViewController() }

            harness.present(side)
            await settle() // the show finishes, and its didShow starts the hide
            await settle() // the hide finishes

            #expect(!harness.sideMenu.visible)
            #expect(harness.visibleSides.isEmpty)
            #expect(harness.delegate.events == ["willShow \(side)", "didShow \(side)", "willHide \(side)", "didHide \(side)"])
        }

        @Test(arguments: Side.allCases)
        func hidingDuringTheOpenAnimationLeavesTheMenuHidden(_ side: Side) async {
            let harness = SideMenuHarness()

            harness.present(side)
            harness.sideMenu.hideMenuViewController() // e.g. a tap on the content while the menu slides in
            await settle()

            #expect(!harness.sideMenu.visible)
            #expect(harness.visibleSides.isEmpty)
            #expect(harness.delegate.events == ["willShow \(side)", "willHide \(side)", "didHide \(side)"])
        }

        @Test
        func releasingTheSideMenuWhileItsMenuHidesDoesNotCrash() async {
            weak var weakSideMenu: AKSideMenu?
            autoreleasepool {
                let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                          leftMenuViewController: UIViewController(),
                                          rightMenuViewController: nil)
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
                window.rootViewController = sideMenu
                window.isHidden = false

                // e.g. a "Log out" menu item: hide the menu, then replace the root controller.
                sideMenu.hideMenuViewController()
                window.rootViewController = UIViewController()
                weakSideMenu = sideMenu
            }

            await settle() // the hide's completion runs after its side menu left the screen

            #expect(weakSideMenu == nil)
        }
    }
}
