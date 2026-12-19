@testable import AKSideMenu
import UIKit
import UIKit.UIGestureRecognizerSubclass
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

    func testShortPansDoNotSendDisappearanceToAMenuThatNeverOpened() {
        let menu = AppearanceRecorder()
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: menu,
                                  rightMenuViewController: nil)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        menu.events.removeAll()

        // Two pans of 30 pt, under the 60 pt open threshold, then released.
        for _ in 0 ..< 2 {
            let pan = FakePanGestureRecognizer()
            for (state, x) in [(UIGestureRecognizer.State.began, 0.0), (.changed, 30.0), (.ended, 30.0)] {
                pan.fakeState = state
                pan.fakeTranslation = CGPoint(x: x, y: 0)
                sideMenu.panGestureRecognized(pan)
            }
            RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        }
        XCTAssertEqual(menu.events, [])

        // A menu that really opened still gets its disappearance on close.
        sideMenu.presentLeftMenuViewController()
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        sideMenu.hideMenuViewController()
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertTrue(menu.events.contains("viewDidDisappear"))
    }

    func testDraggingAnOpenMenuClosedPastTheEdgeStillSendsDisappearance() {
        let menu = AppearanceRecorder()
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: menu,
                                  rightMenuViewController: nil)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false
        sideMenu.presentLeftMenuViewController()
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        menu.events.removeAll()

        // Drag the open content all the way left, past x = 0 (there is no right menu), and release.
        let pan = FakePanGestureRecognizer()
        for (state, x) in [(UIGestureRecognizer.State.began, 0.0), (.changed, -320.0), (.ended, -320.0)] {
            pan.fakeState = state
            pan.fakeTranslation = CGPoint(x: x, y: 0)
            sideMenu.panGestureRecognized(pan)
        }
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))

        XCTAssertTrue(menu.events.contains("viewDidDisappear"))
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

private final class AppearanceRecorder: UIViewController {
    var events: [String] = []

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        events.append("viewWillAppear")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        events.append("viewDidAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        events.append("viewWillDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        events.append("viewDidDisappear")
    }
}

/// A pan recognizer whose state and translation the test drives directly.
private final class FakePanGestureRecognizer: UIPanGestureRecognizer {
    var fakeState: UIGestureRecognizer.State = .possible
    var fakeTranslation: CGPoint = .zero

    override var state: UIGestureRecognizer.State {
        get { fakeState }
        set { fakeState = newValue }
    }

    override func translation(in _: UIView?) -> CGPoint {
        fakeTranslation
    }

    override func setTranslation(_ translation: CGPoint, in _: UIView?) {
        fakeTranslation = translation
    }

    override func velocity(in _: UIView?) -> CGPoint {
        .zero
    }
}
