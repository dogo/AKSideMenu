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
