//
//  AKSideMenu.swift
//  AKSideMenu
//
//  Created by Diogo Autilio on 6/3/16.
//  Copyright © 2016 AnyKey Entertainment. All rights reserved.
//

import UIKit

@MainActor
@objc
public protocol AKSideMenuDelegate {
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, shouldRecognizeGesture recognizer: UIGestureRecognizer, simultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, didRecognizePanGesture recognizer: UIPanGestureRecognizer)
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, willShowMenuViewController menuViewController: UIViewController)
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, didShowMenuViewController menuViewController: UIViewController)
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, willHideMenuViewController menuViewController: UIViewController)
    @objc
    optional func sideMenu(_ sideMenu: AKSideMenu, didHideMenuViewController menuViewController: UIViewController)
}

@IBDesignable
open class AKSideMenu: UIViewController, UIGestureRecognizerDelegate {
    enum MenuState {
        case hidden, left, right
    }

    /// The look of the views at one point of a pan. A nil value means that option is off and the view is left as is.
    struct PanFrame: Equatable {
        var contentScale: CGFloat
        var contentAlpha: CGFloat
        var menuScale: CGFloat?
        var menuAlpha: CGFloat?
        var backgroundScale: CGFloat?
    }

    var menuState = MenuState.hidden
    var visible: Bool { menuState != .hidden }
    var leftMenuVisible: Bool { menuState == .left }
    var rightMenuVisible: Bool { menuState == .right }
    var menuStateAtPanStart = MenuState.hidden
    /// The menu a pan from the closed position announced with willShow, if any.
    weak var menuAnnouncedByPan: UIViewController?
    var originalPoint: CGPoint = .zero
    var contentButton = UIButton()
    var backgroundImageView: UIImageView?
    var menuViewContainer = UIView()
    var contentViewContainer = UIView()

    @IBInspectable public var contentViewStoryboardID: String?
    @IBInspectable public var leftMenuViewStoryboardID: String?
    @IBInspectable public var rightMenuViewStoryboardID: String?
    @IBInspectable public var panFromEdgeZoneWidth: CGFloat = 20.0
    @IBInspectable public var panGestureLeftEnabled: Bool = true
    @IBInspectable public var panGestureRightEnabled: Bool = true
    @IBInspectable public var interactivePopGestureRecognizerEnabled: Bool = true
    @IBInspectable public var scaleContentView: Bool = true
    @IBInspectable public var fadeMenuView: Bool = true
    @IBInspectable public var backgroundTransformScale: CGFloat = 1.7
    @IBInspectable public var scaleBackgroundImageView: Bool = true
    @IBInspectable public var scaleMenuView: Bool = true
    @IBInspectable public var contentViewShadowEnabled: Bool = false
    @IBInspectable public var contentViewShadowColor: UIColor? = .black
    @IBInspectable public var contentViewShadowOffset: CGSize = .zero
    @IBInspectable public var contentViewShadowOpacity: Float = 0.4
    @IBInspectable public var contentViewShadowRadius: CGFloat = 8.0
    @IBInspectable public var contentViewFadeOutAlpha: CGFloat = 1.0
    @IBInspectable public var contentViewScaleValue: CGFloat = 0.7
    @IBInspectable public var contentViewInLandscapeOffsetCenterX: CGFloat = 30.0
    @IBInspectable public var contentViewInPortraitOffsetCenterX: CGFloat = 30.0
    @IBInspectable public var parallaxMenuMinimumRelativeValue: CGFloat = -15
    @IBInspectable public var parallaxMenuMaximumRelativeValue: CGFloat = 15
    @IBInspectable public var parallaxContentMinimumRelativeValue: CGFloat = -25
    @IBInspectable public var parallaxContentMaximumRelativeValue: CGFloat = 25
    @IBInspectable public var parallaxEnabled: Bool = true
    @IBInspectable public var bouncesHorizontally: Bool = true
    @IBInspectable public var menuPrefersStatusBarHidden: Bool = false

    public weak var delegate: AKSideMenuDelegate?
    public var animationDuration: TimeInterval = 0.35
    public var menuViewControllerTransformation: CGAffineTransform? = CGAffineTransform(scaleX: 1.5, y: 1.5)
    public var panGestureEnabled = true
    public var panFromEdge = true
    public var panMinimumOpenThreshold: Float = 60.0
    public var menuPreferredStatusBarStyle = UIStatusBarStyle.default
    public var contentViewController: UIViewController?

    private var _leftMenuViewController: UIViewController?
    private var _rightMenuViewController: UIViewController?

    var isLandscapeLayout: Bool {
        view.bounds.width > view.bounds.height
    }

    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    public required init(contentViewController: UIViewController, leftMenuViewController: UIViewController?, rightMenuViewController: UIViewController?) {
        super.init(nibName: nil, bundle: nil)
        self.contentViewController = contentViewController
        self.leftMenuViewController = leftMenuViewController
        self.rightMenuViewController = rightMenuViewController
    }

    override open func awakeFromNib() {
        super.awakeFromNib()
        // UIKit loads view controllers on the main thread, but NSObject.awakeFromNib is nonisolated.
        MainActor.assumeIsolated {
            if let storyboardID = contentViewStoryboardID {
                contentViewController = storyboard?.instantiateViewController(withIdentifier: storyboardID)
            }
            if let storyboardID = leftMenuViewStoryboardID {
                leftMenuViewController = storyboard?.instantiateViewController(withIdentifier: storyboardID)
            }
            if let storyboardID = rightMenuViewStoryboardID {
                rightMenuViewController = storyboard?.instantiateViewController(withIdentifier: storyboardID)
            }
        }
    }

    override open func viewDidLoad() {
        super.viewDidLoad()

        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        let imageView = UIImageView(frame: view.bounds)
        imageView.image = backgroundImage
        imageView.contentMode = .scaleAspectFill
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        backgroundImageView = imageView

        let button = UIButton(frame: .zero)
        button.addTarget(self, action: #selector(AKSideMenu.hideMenuViewController), for: .touchUpInside)
        contentButton = button

        view.addSubview(imageView)
        view.addSubview(menuViewContainer)
        view.addSubview(contentViewContainer)

        menuViewContainer.frame = view.bounds
        menuViewContainer.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        if let leftMenuViewController = leftMenuViewController {
            addChild(leftMenuViewController)
            leftMenuViewController.view.frame = view.bounds
            leftMenuViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            menuViewContainer.addSubview(leftMenuViewController.view)
            leftMenuViewController.didMove(toParent: self)
        }

        if let rightMenuViewController = rightMenuViewController {
            addChild(rightMenuViewController)
            rightMenuViewController.view.frame = view.bounds
            rightMenuViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            menuViewContainer.addSubview(rightMenuViewController.view)
            rightMenuViewController.didMove(toParent: self)
        }

        contentViewContainer.frame = view.bounds
        contentViewContainer.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        if let contentViewController = contentViewController {
            installContentViewController(contentViewController)
        }

        if fadeMenuView {
            menuViewContainer.alpha = 0
        }

        if scaleBackgroundImageView {
            backgroundImageView?.transform = backgroundTransformMakeScale()
        }

        addMenuViewControllerMotionEffects()

        if panGestureEnabled {
            view.isMultipleTouchEnabled = false
            let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(AKSideMenu.panGestureRecognized(_:)))
            panGestureRecognizer.delegate = self
            view.addGestureRecognizer(panGestureRecognizer)
        }

        updateContentViewShadow()
    }

    // MARK: - Public

    public func presentLeftMenuViewController() {
        guard let leftMenuViewController = leftMenuViewController else { return }

        presentMenuViewContainerWithMenuViewController(leftMenuViewController)
        showMenuViewController(left: true)
    }

    public func presentRightMenuViewController() {
        guard let rightMenuViewController = rightMenuViewController else { return }

        presentMenuViewContainerWithMenuViewController(rightMenuViewController)
        showMenuViewController(left: false)
    }

    @objc
    public func hideMenuViewController() {
        hideMenuViewControllerAnimated(true)
    }

    public func setContentViewController(_ contentViewController: UIViewController, animated: Bool) {
        if self.contentViewController == contentViewController {
            return
        }

        guard isViewLoaded else {
            self.contentViewController = contentViewController
            return
        }

        if !animated {
            if let oldViewController = self.contentViewController, oldViewController.parent == self {
                hideViewController(oldViewController)
            }
            self.contentViewController = contentViewController
            installContentViewController(contentViewController)
            statusBarNeedsAppearanceUpdate()
            updateContentViewShadow()

            if visible {
                addContentViewControllerMotionEffects()
            }
        } else {
            addChild(contentViewController)
            contentViewController.view.alpha = 0
            contentViewController.view.frame = contentViewContainer.bounds
            contentViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            contentViewContainer.addSubview(contentViewController.view)
            if contentButton.superview == contentViewContainer {
                contentViewContainer.bringSubviewToFront(contentButton)
            }

            UIView.animate(withDuration: animationDuration) {
                contentViewController.view.alpha = 1
            } completion: { _ in
                if let contentViewController = self.contentViewController {
                    self.hideViewController(contentViewController)
                }
                contentViewController.didMove(toParent: self)
                self.contentViewController = contentViewController

                self.statusBarNeedsAppearanceUpdate()
                self.updateContentViewShadow()

                if self.visible {
                    self.addContentViewControllerMotionEffects()
                }
            }
        }
    }

    // MARK: - Custom Setters

    public var backgroundImage: UIImage? {
        didSet {
            backgroundImageView?.image = backgroundImage
        }
    }

    public var leftMenuViewController: UIViewController? {
        get {
            _leftMenuViewController
        }
        set {
            if _leftMenuViewController === newValue {
                return
            }

            if let oldViewController = _leftMenuViewController, oldViewController.parent == self {
                hideViewController(oldViewController)
            }

            _leftMenuViewController = newValue

            if let newViewController = newValue {
                installMenuViewController(newViewController)
                newViewController.view.isHidden = rightMenuVisible
            } else if leftMenuVisible {
                hideMenuViewControllerAnimated(false)
            }
        }
    }

    public var rightMenuViewController: UIViewController? {
        get {
            _rightMenuViewController
        }
        set {
            if _rightMenuViewController === newValue {
                return
            }

            if let oldViewController = _rightMenuViewController, oldViewController.parent == self {
                hideViewController(oldViewController)
            }

            _rightMenuViewController = newValue

            if let newViewController = newValue {
                installMenuViewController(newViewController)
                newViewController.view.isHidden = leftMenuVisible
            } else if rightMenuVisible {
                hideMenuViewControllerAnimated(false)
            }
        }
    }

    // MARK: - ViewController Rotation handler

    override open var shouldAutorotate: Bool {
        contentViewController?.shouldAutorotate ?? false
    }

    override open var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        contentViewController?.supportedInterfaceOrientations ?? .all
    }

    override open func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)

        coordinator.animate(alongsideTransition: { _ in
            self.updateVisibleMenuLayout(for: size)
        }, completion: nil)
    }

    func updateVisibleMenuLayout(for size: CGSize) {
        if visible {
            let bounds = CGRect(origin: .zero, size: size)
            menuViewContainer.bounds = bounds
            contentViewContainer.transform = .identity
            contentViewContainer.frame = bounds

            if scaleContentView {
                contentViewContainer.transform = CGAffineTransform(scaleX: contentViewScaleValue, y: contentViewScaleValue)
                updateContentViewAdditionalSafeAreaInsets()
            } else {
                contentViewContainer.transform = .identity
            }

            let center: CGPoint
            let isLandscape = size.width > size.height
            if leftMenuVisible {
                center = CGPoint(x: isLandscape ? contentViewInLandscapeOffsetCenterX + size.width : contentViewInPortraitOffsetCenterX + size.width,
                                 y: contentViewContainer.center.y)
            } else {
                center = CGPoint(x: isLandscape ? -contentViewInLandscapeOffsetCenterX : -contentViewInPortraitOffsetCenterX,
                                 y: contentViewContainer.center.y)
            }
            contentViewContainer.center = center
        }
        updateContentViewShadow()
    }

    // MARK: - Status Bar Appearance Management

    /// The content has slid or scaled far enough that the menu owns the status bar.
    private var isContentViewMoved: Bool {
        scaleContentView ? contentViewContainer.frame.origin.y > 10 : abs(contentViewContainer.frame.origin.x) > 10
    }

    override open var preferredStatusBarStyle: UIStatusBarStyle {
        isContentViewMoved ? menuPreferredStatusBarStyle : contentViewController?.preferredStatusBarStyle ?? .default
    }

    override open var prefersStatusBarHidden: Bool {
        isContentViewMoved ? menuPrefersStatusBarHidden : contentViewController?.prefersStatusBarHidden ?? false
    }

    override open var preferredStatusBarUpdateAnimation: UIStatusBarAnimation {
        let contentAnimation = contentViewController?.preferredStatusBarUpdateAnimation ?? .fade
        guard isContentViewMoved else { return contentAnimation }
        return (rightMenuVisible ? rightMenuViewController : leftMenuViewController)?.preferredStatusBarUpdateAnimation ?? contentAnimation
    }
}
