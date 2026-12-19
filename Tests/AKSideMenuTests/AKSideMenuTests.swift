@testable import AKSideMenu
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

        // The hide animation's completion runs, then the side menu is freed.
        wait(until: weakSideMenu == nil)
    }

    func testSwitchingMenusKeepsOnlyTheShownSideVisible() {
        let leftMenuViewController = UIViewController()
        let rightMenuViewController = UIViewController()
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: leftMenuViewController,
                                  rightMenuViewController: rightMenuViewController)
        let delegate = MenuDelegateSpy()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false

        sideMenu.presentLeftMenuViewController()
        wait(until: delegate.shown.count == 1)
        XCTAssertTrue(sideMenu.leftMenuVisible)
        XCTAssertFalse(sideMenu.rightMenuVisible)

        sideMenu.presentRightMenuViewController()
        wait(until: delegate.shown.count == 2)
        XCTAssertFalse(sideMenu.leftMenuVisible)
        XCTAssertTrue(sideMenu.rightMenuVisible)

        sideMenu.presentLeftMenuViewController()
        wait(until: delegate.shown.count == 3)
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

        let presenters: [() -> Void] = [{ sideMenu.presentLeftMenuViewController() }, { sideMenu.presentRightMenuViewController() }]
        for (index, present) in presenters.enumerated() {
            present()
            wait(until: delegate.hiddenCount == index + 1) // show, then didShow triggers hide

            XCTAssertFalse(sideMenu.visible)
            XCTAssertFalse(sideMenu.leftMenuVisible)
            XCTAssertFalse(sideMenu.rightMenuVisible)
        }
    }

    func testHidingDuringTheOpenAnimationLeavesTheMenuHidden() {
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: UIViewController(),
                                  rightMenuViewController: UIViewController())
        let delegate = MenuDelegateSpy()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false

        let presenters: [() -> Void] = [{ sideMenu.presentLeftMenuViewController() }, { sideMenu.presentRightMenuViewController() }]
        for (index, present) in presenters.enumerated() {
            present()
            sideMenu.hideMenuViewController() // e.g. a tap on the content while the menu is still sliding in
            wait(until: delegate.hidden.count == index + 1) // the show's completion ran first: it started first

            XCTAssertFalse(sideMenu.visible)
            XCTAssertFalse(sideMenu.leftMenuVisible)
            XCTAssertFalse(sideMenu.rightMenuVisible)
        }
        XCTAssertEqual(delegate.shown, [])
    }

    /// Spins the run loop until `condition` holds. Animations run in real time, and CI runners can be slow.
    private func wait(until condition: @autoclosure () -> Bool, timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            guard Date() < deadline else { return XCTFail("Timed out waiting", file: file, line: line) }
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
        }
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
        let delegate = MenuDelegateSpy()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false
        wait(until: menu.events.contains("viewDidAppear")) // the menu's view is in the hierarchy from launch
        menu.events.removeAll()

        // Two pans of 30 pt, under the 60 pt open threshold, then released.
        for index in 0 ..< 2 {
            let pan = FakePanGestureRecognizer()
            for (state, translationX) in [(UIGestureRecognizer.State.began, 0.0), (.changed, 30.0), (.ended, 30.0)] {
                pan.fakeState = state
                pan.fakeTranslation = CGPoint(x: translationX, y: 0)
                sideMenu.panGestureRecognized(pan)
            }
            wait(until: delegate.hidden.count == index + 1) // the snap back finished
        }
        XCTAssertEqual(menu.events, [])

        // A menu that really opened still gets its disappearance on close.
        sideMenu.presentLeftMenuViewController()
        wait(until: delegate.shown.count == 1)
        sideMenu.hideMenuViewController()
        wait(until: menu.events.contains("viewDidDisappear"))
    }

    func testDraggingAnOpenMenuClosedPastTheEdgeStillSendsDisappearance() {
        let menu = AppearanceRecorder()
        let sideMenu = AKSideMenu(contentViewController: UIViewController(),
                                  leftMenuViewController: menu,
                                  rightMenuViewController: nil)
        let delegate = MenuDelegateSpy()
        sideMenu.delegate = delegate
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = sideMenu
        window.isHidden = false
        sideMenu.presentLeftMenuViewController()
        wait(until: delegate.shown.count == 1)
        menu.events.removeAll()

        // Drag the open content all the way left, past x = 0 (there is no right menu), and release.
        let pan = FakePanGestureRecognizer()
        for (state, translationX) in [(UIGestureRecognizer.State.began, 0.0), (.changed, -320.0), (.ended, -320.0)] {
            pan.fakeState = state
            pan.fakeTranslation = CGPoint(x: translationX, y: 0)
            sideMenu.panGestureRecognized(pan)
        }

        wait(until: menu.events.contains("viewDidDisappear"))
    }

    static var allTests = [
        ("testSideMenuViewControllerFindsAncestor", testSideMenuViewControllerFindsAncestor),
        ("testSetContentViewControllerWithoutAnimationReplacesChildController", testSetContentViewControllerWithoutAnimationReplacesChildController),
        ("testReplacingMenuViewControllerUpdatesChildController", testReplacingMenuViewControllerUpdatesChildController),
    ]
}

private final class MenuDelegateSpy: AKSideMenuDelegate {
    var shown: [UIViewController] = []
    var hidden: [UIViewController] = []

    func sideMenu(_: AKSideMenu, didShowMenuViewController menuViewController: UIViewController) {
        shown.append(menuViewController)
    }

    func sideMenu(_: AKSideMenu, didHideMenuViewController menuViewController: UIViewController) {
        hidden.append(menuViewController)
    }
}

/// Dismisses the menu as soon as it reports being shown.
private final class HideOnShowDelegate: AKSideMenuDelegate {
    var hiddenCount = 0

    func sideMenu(_ sideMenu: AKSideMenu, didShowMenuViewController _: UIViewController) {
        sideMenu.hideMenuViewController()
    }

    func sideMenu(_: AKSideMenu, didHideMenuViewController _: UIViewController) {
        hiddenCount += 1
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
