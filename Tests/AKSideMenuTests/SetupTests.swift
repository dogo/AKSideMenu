@testable import AKSideMenu
import Testing
import UIKit

extension AKSideMenuTests {
    /// Building the side menu and replacing its parts.
    @MainActor
    struct Setup {
        @Test
        func aContentControllerFindsItsSideMenu() {
            let rootViewController = UIViewController()
            let sideMenu = AKSideMenu(contentViewController: UINavigationController(rootViewController: rootViewController),
                                      leftMenuViewController: UIViewController(),
                                      rightMenuViewController: nil)

            sideMenu.loadViewIfNeeded()

            #expect(rootViewController.sideMenuViewController === sideMenu)
        }

        @Test(arguments: [false, true])
        func replacingTheContentControllerSwapsTheChild(animated: Bool) async {
            let initialViewController = UIViewController()
            let sideMenu = AKSideMenu(contentViewController: initialViewController,
                                      leftMenuViewController: nil,
                                      rightMenuViewController: nil)
            sideMenu.loadViewIfNeeded()
            let replacement = UIViewController()

            sideMenu.setContentViewController(replacement, animated: animated)
            await settle()

            #expect(initialViewController.parent == nil)
            #expect(replacement.parent === sideMenu)
            #expect(sideMenu.contentViewController === replacement)
            #expect(replacement.view.superview != nil)
        }

        @Test
        func replacingAMenuControllerSwapsTheChild() {
            let initialViewController = UIViewController()
            let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                      leftMenuViewController: initialViewController,
                                      rightMenuViewController: nil)
            sideMenu.loadViewIfNeeded()
            let replacement = UIViewController()

            sideMenu.leftMenuViewController = replacement

            #expect(initialViewController.parent == nil)
            #expect(replacement.parent === sideMenu)
            #expect(sideMenu.leftMenuViewController === replacement)
            #expect(replacement.view.superview != nil)
        }

        @Test
        func settingTheBackgroundImageAfterLoadShowsIt() {
            let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                      leftMenuViewController: nil,
                                      rightMenuViewController: nil)
            sideMenu.loadViewIfNeeded()
            let image = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }

            sideMenu.backgroundImage = image

            #expect(sideMenu.backgroundImageView?.image === image)
        }

        @Test
        func theInitialContentViewResizesWithTheSideMenu() {
            let contentViewController = PlainViewController()
            let sideMenu = AKSideMenu(contentViewController: contentViewController,
                                      leftMenuViewController: nil,
                                      rightMenuViewController: nil)
            sideMenu.loadViewIfNeeded()

            sideMenu.view.frame = CGRect(x: 0, y: 0, width: 480, height: 320) // e.g. a rotation

            #expect(contentViewController.view.frame.size == CGSize(width: 480, height: 320))
        }
    }
}

/// A controller whose `loadView` sets a plain view, which starts with no autoresizing mask.
private final class PlainViewController: UIViewController {
    override func loadView() {
        view = UIView()
    }
}
