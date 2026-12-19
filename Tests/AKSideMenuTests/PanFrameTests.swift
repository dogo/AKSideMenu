@testable import AKSideMenu
import Testing
import UIKit

extension AKSideMenuTests {
    /// The scales and alphas a pan gives the views, without any view on screen.
    @MainActor
    struct PanFrameMath {
        private func makeSideMenu(_ configure: (AKSideMenu) -> Void = { _ in }) -> AKSideMenu {
            let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                      leftMenuViewController: UIViewController(),
                                      rightMenuViewController: nil)
            configure(sideMenu)
            return sideMenu
        }

        @Test
        func atRestEverythingIsAtItsClosedLook() {
            let frame = makeSideMenu().panFrame(progress: 0)

            #expect(frame == .init(contentScale: 1, contentAlpha: 1, menuScale: 1.5, menuAlpha: 0, backgroundScale: 1.7))
        }

        @Test
        func fullyOpenEverythingIsAtItsOpenLook() {
            let frame = makeSideMenu().panFrame(progress: 1)

            #expect(frame.contentScale.isApproximately(0.7))
            #expect(frame.menuScale == 1)
            #expect(frame.menuAlpha == 1)
            #expect(frame.backgroundScale?.isApproximately(1) == true)
        }

        @Test
        func theContentFadesTowardItsFadeOutAlpha() {
            let frame = makeSideMenu { $0.contentViewFadeOutAlpha = 0.4 }.panFrame(progress: 0.5)

            #expect(frame.contentAlpha.isApproximately(0.7))
        }

        @Test
        func bouncingPastOpenShrinksFurtherAndTheBackgroundStopsAtItsSize() {
            let frame = makeSideMenu().panFrame(progress: 1.6)

            #expect(frame.contentScale.isApproximately(0.52))
            #expect(frame.menuScale?.isApproximately(0.7) == true)
            #expect(frame.backgroundScale == 1) // 1.7 - 0.7 × 1.6 is under 1
        }

        @Test
        func withoutBouncesNothingGoesPastItsOpenLook() {
            let frame = makeSideMenu { $0.bouncesHorizontally = false }.panFrame(progress: 1.6)

            #expect(frame.contentScale.isApproximately(0.7))
            #expect(frame.menuScale == 1)
            #expect(frame.backgroundScale == 1)
        }

        @Test
        func optionsThatAreOffLeaveTheirViewsAlone() {
            let frame = makeSideMenu {
                $0.scaleContentView = false
                $0.scaleMenuView = false
                $0.fadeMenuView = false
                $0.scaleBackgroundImageView = false
            }.panFrame(progress: 0.5)

            #expect(frame == .init(contentScale: 1, contentAlpha: 1, menuScale: nil, menuAlpha: nil, backgroundScale: nil))
        }

        /// The pan must pick up exactly where hide left the views, and arrive exactly where show puts them.
        @Test(arguments: [(menuScale: CGFloat?.some(1.5), backgroundScale: CGFloat(1.7)), // the defaults
                          (1.2, 2.0),
                          (nil, 1.3)])
        func thePanRunsFromTheClosedLookToTheOpenLook(menuScale: CGFloat?, backgroundScale: CGFloat) async {
            let harness = SideMenuHarness(sides: [.left])
            let sideMenu = harness.sideMenu
            sideMenu.menuViewControllerTransformation = menuScale.map { CGAffineTransform(scaleX: $0, y: $0) }
            sideMenu.backgroundTransformScale = backgroundScale

            harness.present(.left)
            await settle()
            let open = (menu: sideMenu.menuViewContainer.transform.a, background: sideMenu.backgroundImageView?.transform.a)
            sideMenu.hideMenuViewController()
            await settle()
            let closed = (menu: sideMenu.menuViewContainer.transform.a, background: sideMenu.backgroundImageView?.transform.a)

            let start = sideMenu.panFrame(progress: 0)
            let end = sideMenu.panFrame(progress: 1)
            #expect(start.menuScale?.isApproximately(closed.menu) == true)
            #expect(start.backgroundScale?.isApproximately(closed.background ?? .nan) == true)
            #expect(end.menuScale?.isApproximately(open.menu) == true)
            #expect(end.backgroundScale?.isApproximately(open.background ?? .nan) == true)
        }

        @Test
        func aContentScaleAboveOneIsMirroredBelowOne() {
            let frame = makeSideMenu { $0.contentViewScaleValue = 1.2 }.panFrame(progress: 1)

            #expect(frame.contentScale.isApproximately(0.8)) // 1 - (1.2 - 1)
        }
    }
}

private extension CGFloat {
    func isApproximately(_ other: CGFloat) -> Bool {
        abs(self - other) < 0.0001
    }
}
