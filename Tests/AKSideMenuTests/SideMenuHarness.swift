@testable import AKSideMenu
import UIKit.UIGestureRecognizerSubclass

enum Side: String, CaseIterable {
    case left, right
}

/// A side menu on screen in its own window. It records the delegate callbacks and the menus'
/// appearance events, and can drive the pan gesture.
@MainActor
final class SideMenuHarness {
    let sideMenu: AKSideMenu
    let delegate = DelegateRecorder()
    private let leftMenu = AppearanceRecorder()
    private let rightMenu = AppearanceRecorder()
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))

    /// - Parameter sides: the menus the side menu gets; the others are nil.
    init(sides: [Side] = Side.allCases) {
        sideMenu = AKSideMenu(contentViewController: UIViewController(),
                              leftMenuViewController: sides.contains(.left) ? leftMenu : nil,
                              rightMenuViewController: sides.contains(.right) ? rightMenu : nil)
        delegate.names = [ObjectIdentifier(leftMenu): Side.left.rawValue, ObjectIdentifier(rightMenu): Side.right.rawValue]
        sideMenu.delegate = delegate
        window.rootViewController = sideMenu
        window.isHidden = false
    }

    func menu(_ side: Side) -> AppearanceRecorder {
        side == .left ? leftMenu : rightMenu
    }

    /// The sides the side menu reports as visible.
    var visibleSides: [Side] {
        Side.allCases.filter { $0 == .left ? sideMenu.leftMenuVisible : sideMenu.rightMenuVisible }
    }

    func present(_ side: Side) {
        switch side {
        case .left:
            sideMenu.presentLeftMenuViewController()
        case .right:
            sideMenu.presentRightMenuViewController()
        }
    }

    /// Drags the content from x = 0 through `translations` and releases it, moving in the direction of the last one.
    func pan(through translations: [CGFloat]) {
        let recognizer = FakePanGestureRecognizer()
        let steps = [(UIGestureRecognizer.State.began, 0)] + translations.map { (.changed, $0) } + [(.ended, translations.last ?? 0)]
        recognizer.fakeVelocity = CGPoint(x: (translations.last ?? 0) * 10, y: 0)
        for (state, translationX) in steps {
            recognizer.fakeState = state
            recognizer.fakeTranslation = CGPoint(x: translationX, y: 0)
            sideMenu.panGestureRecognized(recognizer)
        }
    }
}

/// Records the delegate callbacks as "<callback> <side>", for example "didShow left".
final class DelegateRecorder: AKSideMenuDelegate {
    var names: [ObjectIdentifier: String] = [:]
    var events: [String] = []
    /// Runs inside `didShowMenuViewController`.
    var onDidShow: ((AKSideMenu) -> Void)?

    private func record(_ callback: String, _ menu: UIViewController) {
        events.append("\(callback) \(names[ObjectIdentifier(menu)] ?? "?")")
    }

    func sideMenu(_: AKSideMenu, willShowMenuViewController menuViewController: UIViewController) {
        record("willShow", menuViewController)
    }

    func sideMenu(_ sideMenu: AKSideMenu, didShowMenuViewController menuViewController: UIViewController) {
        record("didShow", menuViewController)
        onDidShow?(sideMenu)
    }

    func sideMenu(_: AKSideMenu, willHideMenuViewController menuViewController: UIViewController) {
        record("willHide", menuViewController)
    }

    func sideMenu(_: AKSideMenu, didHideMenuViewController menuViewController: UIViewController) {
        record("didHide", menuViewController)
    }
}

/// Records its appearance callbacks, for example "didAppear".
final class AppearanceRecorder: UIViewController {
    var events: [String] = []

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        events.append("willAppear")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        events.append("didAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        events.append("willDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        events.append("didDisappear")
    }
}

/// A pan recognizer whose state, translation and velocity the test sets directly.
final class FakePanGestureRecognizer: UIPanGestureRecognizer {
    var fakeState: UIGestureRecognizer.State = .possible
    var fakeTranslation: CGPoint = .zero
    var fakeVelocity: CGPoint = .zero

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
        fakeVelocity
    }
}
