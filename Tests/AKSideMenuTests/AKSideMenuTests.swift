@testable import AKSideMenu
import UIKit
import XCTest

final class AKSideMenuTests: XCTestCase {
    func testSideMenuViewControllerFindsAncestor() {
        let rootViewController = UIViewController()
        let navigationController = UINavigationController(rootViewController: rootViewController)
        let sideMenu = AKSideMenu(contentViewController: navigationController,
                                  leftMenuViewController: UIViewController(),
                                  rightMenuViewController: nil)

        sideMenu.loadViewIfNeeded()

        XCTAssertIdentical(rootViewController.sideMenuViewController, sideMenu)
    }

    func testSetContentViewControllerWithoutAnimationReplacesChildController() {
        let initialContentViewController = UIViewController()
        let sideMenu = AKSideMenu(contentViewController: initialContentViewController,
                                  leftMenuViewController: nil,
                                  rightMenuViewController: nil)
        sideMenu.loadViewIfNeeded()

        let replacementViewController = UIViewController()
        sideMenu.setContentViewController(replacementViewController, animated: false)

        XCTAssertNil(initialContentViewController.parent)
        XCTAssertIdentical(replacementViewController.parent, sideMenu)
        XCTAssertIdentical(sideMenu.contentViewController, replacementViewController)
        XCTAssertNotNil(replacementViewController.view.superview)
    }

    func testReplacingMenuViewControllerUpdatesChildController() {
        let initialMenuViewController = UIViewController()
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: initialMenuViewController,
                                  rightMenuViewController: nil)
        sideMenu.loadViewIfNeeded()

        let replacementMenuViewController = UIViewController()
        sideMenu.leftMenuViewController = replacementMenuViewController

        XCTAssertNil(initialMenuViewController.parent)
        XCTAssertIdentical(replacementMenuViewController.parent, sideMenu)
        XCTAssertIdentical(sideMenu.leftMenuViewController, replacementMenuViewController)
        XCTAssertNotNil(replacementMenuViewController.view.superview)
    }

    func testSettingBackgroundImageAfterViewLoadShowsTheNewImage() {
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: nil,
                                  rightMenuViewController: nil)
        sideMenu.loadViewIfNeeded()

        let image = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }
        sideMenu.backgroundImage = image

        XCTAssertIdentical(sideMenu.backgroundImageView?.image, image)
    }

    func testReleasingSideMenuWhileMenuHidesDoesNotCrash() {
        weak var weakSideMenu: AKSideMenu?

        autoreleasepool {
            let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                      leftMenuViewController: UIViewController(),
                                      rightMenuViewController: nil)
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
            window.rootViewController = sideMenu
            window.isHidden = false

            // e.g. a "Log out" menu item: hide the menu, then swap the root controller.
            sideMenu.hideMenuViewController()
            window.rootViewController = UIViewController()
            weakSideMenu = sideMenu
        }

        // Let the hide animation finish and run its completion.
        RunLoop.main.run(until: Date().addingTimeInterval(1))

        XCTAssertNil(weakSideMenu)
    }

    func testSwitchingMenusKeepsOnlyTheShownSideVisible() {
        let leftMenuViewController = UIViewController()
        let rightMenuViewController = UIViewController()
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: leftMenuViewController,
                                  rightMenuViewController: rightMenuViewController)
        let delegate = ShownMenuSpy()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false

        sideMenu.presentLeftMenuViewController()
        waitForAnimations()
        XCTAssertTrue(sideMenu.leftMenuVisible)
        XCTAssertFalse(sideMenu.rightMenuVisible)

        sideMenu.presentRightMenuViewController()
        waitForAnimations()
        XCTAssertFalse(sideMenu.leftMenuVisible)
        XCTAssertTrue(sideMenu.rightMenuVisible)

        sideMenu.presentLeftMenuViewController()
        waitForAnimations()
        XCTAssertTrue(sideMenu.leftMenuVisible)
        XCTAssertFalse(sideMenu.rightMenuVisible)

        XCTAssertEqual(delegate.shown.map(ObjectIdentifier.init),
                       [leftMenuViewController, rightMenuViewController, leftMenuViewController].map(ObjectIdentifier.init))
    }

    func testHidingFromDidShowCallbackLeavesTheMenuHidden() {
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: UIViewController(),
                                  rightMenuViewController: UIViewController())
        let delegate = HideOnShowDelegate()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false

        for present in [{ sideMenu.presentLeftMenuViewController() }, { sideMenu.presentRightMenuViewController() }] {
            present()
            waitForAnimations() // show, then didShow triggers hide
            waitForAnimations() // hide

            XCTAssertFalse(sideMenu.visible)
            XCTAssertFalse(sideMenu.leftMenuVisible)
            XCTAssertFalse(sideMenu.rightMenuVisible)
        }
    }

    func testHidingDuringTheOpenAnimationLeavesTheMenuHidden() {
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: UIViewController(),
                                  rightMenuViewController: UIViewController())
        let delegate = ShownMenuSpy()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false

        for present in [{ sideMenu.presentLeftMenuViewController() }, { sideMenu.presentRightMenuViewController() }] {
            present()
            sideMenu.hideMenuViewController() // e.g. a tap on the content while the menu is still sliding in
            waitForAnimations()

            XCTAssertFalse(sideMenu.visible)
            XCTAssertFalse(sideMenu.leftMenuVisible)
            XCTAssertFalse(sideMenu.rightMenuVisible)
        }
        XCTAssertEqual(delegate.shown, [])
    }

    private func waitForAnimations() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
    }

    func testInitialContentViewResizesWithTheSideMenu() {
        let contentViewController = CustomViewController()
        let sideMenu = AKSideMenu(contentViewController: contentViewController,
                                  leftMenuViewController: nil,
                                  rightMenuViewController: nil)
        sideMenu.loadViewIfNeeded()

        // e.g. a rotation resizes the side menu's view.
        sideMenu.view.frame = CGRect(x: 0, y: 0, width: 480, height: 320)

        XCTAssertEqual(contentViewController.view.frame.size, CGSize(width: 480, height: 320))
    }

    static var allTests = [
        ("testSideMenuViewControllerFindsAncestor", testSideMenuViewControllerFindsAncestor),
        ("testSetContentViewControllerWithoutAnimationReplacesChildController", testSetContentViewControllerWithoutAnimationReplacesChildController),
        ("testReplacingMenuViewControllerUpdatesChildController", testReplacingMenuViewControllerUpdatesChildController),
    ]
}

private final class ShownMenuSpy: AKSideMenuDelegate {
    var shown: [UIViewController] = []

    func sideMenu(_: AKSideMenu, didShowMenuViewController menuViewController: UIViewController) {
        shown.append(menuViewController)
    }
}

/// Dismisses the menu as soon as it reports being shown.
private final class HideOnShowDelegate: AKSideMenuDelegate {
    func sideMenu(_ sideMenu: AKSideMenu, didShowMenuViewController _: UIViewController) {
        sideMenu.hideMenuViewController()
    }
}

/// A controller whose `loadView` sets a plain view, which starts with no autoresizing mask.
private final class CustomViewController: UIViewController {
    override func loadView() {
        view = UIView()
    }
}
