//
//  AKSideMenu.swift
//  AKSideMenu
//
//  Created by Diogo Autilio on 6/3/16.
//  Copyright © 2016 AnyKey Entertainment. All rights reserved.
//

import UIKit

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
    var sideMenuDelegateNotify = false
    var menuStateAtPanStart = MenuState.hidden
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

    private var isLandscapeLayout: Bool {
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
        if let storybroadID = contentViewStoryboardID {
            contentViewController = storyboard?.instantiateViewController(withIdentifier: storybroadID)
        }
        if let storybroadID = leftMenuViewStoryboardID {
            leftMenuViewController = storyboard?.instantiateViewController(withIdentifier: storybroadID)
        }
        if let storybroadID = rightMenuViewStoryboardID {
            rightMenuViewController = storyboard?.instantiateViewController(withIdentifier: storybroadID)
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

            UIView.animate(withDuration: animationDuration, animations: {
                contentViewController.view.alpha = 1
            }, completion: { _ in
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
            })
        }
    }

    // MARK: - Private

    func presentMenuViewContainerWithMenuViewController(_ menuViewController: UIViewController) {
        menuViewContainer.transform = .identity

        if scaleBackgroundImageView {
            backgroundImageView?.transform = .identity
            backgroundImageView?.frame = view.bounds
        }

        menuViewContainer.frame = view.bounds

        if let transform = menuViewControllerTransformation, scaleMenuView {
            menuViewContainer.transform = transform
        }

        if fadeMenuView {
            menuViewContainer.alpha = 0
        }

        if scaleBackgroundImageView {
            backgroundImageView?.transform = backgroundTransformMakeScale()
        }

        delegate?.sideMenu?(self, willShowMenuViewController: menuViewController)
    }

    /// A pan passes the state it started in: a drag past the edge clears `menuState` before the pan ends,
    /// and reopening the menu the pan started on is not a new show.
    func showMenuViewController(left: Bool, panStartState: MenuState? = nil) {
        guard let menuViewController = left ? leftMenuViewController : rightMenuViewController else { return }

        // Commit the state now: a hide during the animation (or from didShow) resets it and must win.
        let shownState: MenuState = left ? .left : .right
        let wasShown = (panStartState ?? menuState) == shownState
        menuState = shownState

        menuViewController.beginAppearanceTransition(true, animated: true)
        leftMenuViewController?.view.isHidden = !left
        rightMenuViewController?.view.isHidden = left
        view.window?.endEditing(true)
        addContentButton()
        updateContentViewShadow()
        resetContentViewScale()

        UIView.animate(withDuration: animationDuration, animations: {
            if self.scaleContentView {
                self.contentViewContainer.transform = CGAffineTransform(scaleX: self.contentViewScaleValue, y: self.contentViewScaleValue)
                self.updateContentViewAdditionalSafeAreaInsets()
            } else {
                self.contentViewContainer.transform = .identity
            }

            let offset = self.isLandscapeLayout ? self.contentViewInLandscapeOffsetCenterX : self.contentViewInPortraitOffsetCenterX
            self.contentViewContainer.center = CGPoint(x: left ? offset + self.view.frame.width : -offset,
                                                       y: self.contentViewContainer.center.y)

            if self.fadeMenuView {
                self.menuViewContainer.alpha = 1.0
            }
            self.contentViewContainer.alpha = self.contentViewFadeOutAlpha
            self.menuViewContainer.transform = .identity
            if self.scaleBackgroundImageView {
                self.backgroundImageView?.transform = .identity
            }
        }, completion: { (_: Bool) in
            menuViewController.endAppearanceTransition()

            // Hidden (or switched) while animating: this show is stale.
            guard self.menuState == shownState else { return }
            self.addContentViewControllerMotionEffects()
            if !wasShown {
                self.delegate?.sideMenu?(self, didShowMenuViewController: menuViewController)
            }
        })
        statusBarNeedsAppearanceUpdate()
    }

    func hideViewController(_ viewController: UIViewController) {
        viewController.willMove(toParent: nil)
        viewController.view.removeFromSuperview()
        viewController.removeFromParent()
    }

    func installContentViewController(_ viewController: UIViewController) {
        guard isViewLoaded else { return }

        addChild(viewController)
        viewController.view.frame = contentViewContainer.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        contentViewContainer.addSubview(viewController.view)
        if contentButton.superview == contentViewContainer {
            contentViewContainer.bringSubviewToFront(contentButton)
        }
        viewController.didMove(toParent: self)
    }

    func installMenuViewController(_ viewController: UIViewController) {
        guard isViewLoaded else { return }

        addChild(viewController)
        viewController.view.frame = view.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        menuViewContainer.addSubview(viewController.view)
        viewController.didMove(toParent: self)

        if visible {
            view.bringSubviewToFront(contentViewContainer)
        }
    }

    /// A pan passes the state it started in: a drag past the edge clears `menuState` before the pan ends,
    /// and a menu the pan never opened gets no disappearance callbacks.
    func hideMenuViewControllerAnimated(_ animated: Bool, panStartState: MenuState? = nil) {
        let closingState = panStartState ?? menuState
        let visibleMenuViewController = closingState == .right ? rightMenuViewController : leftMenuViewController
        let disappearingMenuViewController = panStartState == .hidden ? nil : visibleMenuViewController

        disappearingMenuViewController?.beginAppearanceTransition(false, animated: animated)

        if let viewController = visibleMenuViewController {
            delegate?.sideMenu?(self, willHideMenuViewController: viewController)
        }

        menuState = .hidden
        contentButton.removeFromSuperview()

        let animationBlock = { [self] in
            contentViewContainer.transform = .identity
            contentViewContainer.frame = view.bounds
            updateContentViewAdditionalSafeAreaInsets()

            if let transform = menuViewControllerTransformation, scaleMenuView {
                menuViewContainer.transform = transform
            }
            if fadeMenuView {
                menuViewContainer.alpha = 0
            }
            contentViewContainer.alpha = 1

            if scaleBackgroundImageView {
                backgroundImageView?.transform = backgroundTransformMakeScale()
            }
            if parallaxEnabled {
                for effect in contentViewContainer.motionEffects {
                    contentViewContainer.removeMotionEffect(effect)
                }
            }
        }

        let completionBlock = { [self] in
            disappearingMenuViewController?.endAppearanceTransition()
            statusBarNeedsAppearanceUpdate()
            if !visible {
                if let viewController = visibleMenuViewController {
                    delegate?.sideMenu?(self, didHideMenuViewController: viewController)
                }
            }
        }

        if animated {
            UIView.animate(withDuration: animationDuration, animations: {
                animationBlock()
            }, completion: { _ in
                completionBlock()
            })
        } else {
            animationBlock()
            completionBlock()
        }
    }

    func addContentButton() {
        guard contentButton.superview == nil else {
            return
        }

        contentButton.autoresizingMask = []
        contentButton.frame = contentViewContainer.bounds
        contentButton.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        contentViewContainer.addSubview(contentButton)
    }

    func statusBarNeedsAppearanceUpdate() {
        UIView.animate(withDuration: 0.3) {
            self.setNeedsStatusBarAppearanceUpdate()
        }
    }

    func updateContentViewShadow() {
        let layer = contentViewContainer.layer
        guard contentViewShadowEnabled else {
            layer.shadowPath = nil
            layer.shadowOpacity = 0
            return
        }

        let path = UIBezierPath(rect: layer.bounds)
        layer.shadowPath = path.cgPath
        layer.shadowOffset = contentViewShadowOffset
        layer.shadowOpacity = contentViewShadowOpacity
        layer.shadowRadius = contentViewShadowRadius
        if let color = contentViewShadowColor?.cgColor {
            layer.shadowColor = color
        }
    }

    func resetContentViewScale() {
        let transform = contentViewContainer.transform
        let scale: CGFloat = sqrt(transform.a * transform.a + transform.c * transform.c)
        let frame = contentViewContainer.frame
        contentViewContainer.transform = .identity
        contentViewContainer.transform = CGAffineTransform(scaleX: scale, y: scale)
        contentViewContainer.frame = frame
    }

    func backgroundTransformMakeScale() -> CGAffineTransform {
        CGAffineTransform(scaleX: backgroundTransformScale, y: backgroundTransformScale)
    }

    func updateContentViewAdditionalSafeAreaInsets() {
        if var insets = contentViewController?.additionalSafeAreaInsets {
            insets.top = contentViewContainer.frame.minY
            let topSafeArea = view.safeAreaLayoutGuide.layoutFrame.minY
            if insets.top > topSafeArea {
                insets.top = topSafeArea
            } else if insets.top < .zero {
                insets.top = .zero
            }
            insets.bottom = view.frame.maxY - contentViewContainer.frame.maxY
            let bottomSafeArea = view.frame.maxY - view.safeAreaLayoutGuide.layoutFrame.maxY
            if insets.bottom > bottomSafeArea {
                insets.bottom = bottomSafeArea
            } else if insets.bottom < .zero {
                insets.bottom = .zero
            }
            contentViewController?.additionalSafeAreaInsets = insets
        }
    }

    // MARK: - Motion Effects (Private)

    func addMenuViewControllerMotionEffects() {
        if parallaxEnabled {
            for effect in menuViewContainer.motionEffects {
                menuViewContainer.removeMotionEffect(effect)
            }
            let interpolationHorizontal = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongHorizontalAxis)
            interpolationHorizontal.minimumRelativeValue = parallaxMenuMinimumRelativeValue
            interpolationHorizontal.maximumRelativeValue = parallaxMenuMaximumRelativeValue

            let interpolationVertical = UIInterpolatingMotionEffect(keyPath: "center.y", type: .tiltAlongVerticalAxis)
            interpolationVertical.minimumRelativeValue = parallaxMenuMinimumRelativeValue
            interpolationVertical.maximumRelativeValue = parallaxMenuMaximumRelativeValue

            menuViewContainer.addMotionEffect(interpolationHorizontal)
            menuViewContainer.addMotionEffect(interpolationVertical)
        }
    }

    func addContentViewControllerMotionEffects() {
        if parallaxEnabled {
            for effect in contentViewContainer.motionEffects {
                contentViewContainer.removeMotionEffect(effect)
            }

            UIView.animate(withDuration: 0.2) {
                let interpolationHorizontal = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongHorizontalAxis)
                interpolationHorizontal.minimumRelativeValue = self.parallaxContentMinimumRelativeValue
                interpolationHorizontal.maximumRelativeValue = self.parallaxContentMaximumRelativeValue

                let interpolationVertical = UIInterpolatingMotionEffect(keyPath: "center.y", type: .tiltAlongVerticalAxis)
                interpolationVertical.minimumRelativeValue = self.parallaxContentMinimumRelativeValue
                interpolationVertical.maximumRelativeValue = self.parallaxContentMaximumRelativeValue

                self.contentViewContainer.addMotionEffect(interpolationHorizontal)
                self.contentViewContainer.addMotionEffect(interpolationVertical)
            }
        }
    }

    // MARK: - <UIGestureRecognizerDelegate>

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        delegate?.sideMenu?(self, shouldRecognizeGesture: gestureRecognizer, simultaneouslyWith: otherGestureRecognizer) ?? false
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        delegate?.sideMenu?(self, gestureRecognizer: gestureRecognizer, shouldRequireFailureOf: otherGestureRecognizer) ?? false
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        delegate?.sideMenu?(self, gestureRecognizer: gestureRecognizer, shouldBeRequiredToFailBy: otherGestureRecognizer) ?? false
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if interactivePopGestureRecognizerEnabled,
           let navigationController = contentViewController as? UINavigationController,
           navigationController.viewControllers.count > 1,
           navigationController.interactivePopGestureRecognizer?.isEnabled ?? false
        {
            return false
        }

        if panFromEdge, gestureRecognizer is UIPanGestureRecognizer, !visible {
            let point: CGPoint = touch.location(in: gestureRecognizer.view)
            if (panGestureLeftEnabled && point.x < panFromEdgeZoneWidth) || (panGestureRightEnabled && point.x > view.frame.size.width - panFromEdgeZoneWidth) {
                return true
            } else {
                return false
            }
        }
        return true
    }

    // MARK: - Pan gesture recognizer (Private)

    @objc
    func panGestureRecognized(_ recognizer: UIPanGestureRecognizer) {
        delegate?.sideMenu?(self, didRecognizePanGesture: recognizer)

        if !panGestureEnabled {
            return
        }

        if recognizer.state == .began {
            recognizerBegan()
        }

        if recognizer.state == .changed {
            recognizerChanged(recognizer)
        }

        if recognizer.state == .ended {
            recognizerEnded(recognizer)
        }
    }

    // MARK: - Regonizer States

    private func recognizerBegan() {
        updateContentViewShadow()

        originalPoint = CGPoint(x: contentViewContainer.center.x - contentViewContainer.bounds.width / 2.0,
                                y: contentViewContainer.center.y - contentViewContainer.bounds.height / 2.0)
        menuViewContainer.transform = .identity
        if scaleBackgroundImageView {
            backgroundImageView?.transform = .identity
            backgroundImageView?.frame = view.bounds
        }
        menuViewContainer.frame = view.bounds
        view.window?.endEditing(true)
        sideMenuDelegateNotify = false
        // Read at the start: recognizerChanged may clear `menuState` mid-pan.
        menuStateAtPanStart = menuState
    }

    private func recognizerChanged(_ recognizer: UIPanGestureRecognizer) {
        var point = recognizer.translation(in: view)
        let frame = panFrame(progress: panProgress(translationX: point.x))
        applyToMenuAndBackground(frame)

        point.x = clampedPanTranslationX(point.x)
        recognizer.setTranslation(point, in: view)
        notifyWillShowOnce(translationX: point.x)

        contentViewContainer.transform = CGAffineTransform(scaleX: frame.contentScale, y: frame.contentScale).translatedBy(x: point.x, y: 0)
        leftMenuViewController?.view.isHidden = contentViewContainer.frame.origin.x < 0
        rightMenuViewController?.view.isHidden = contentViewContainer.frame.origin.x > 0
        snapBackIfNoMenuOnThatSide()

        updateContentViewAdditionalSafeAreaInsets()
        statusBarNeedsAppearanceUpdate()
    }

    /// How far a pan has moved the content: 0 is closed, 1 is open, and up to 1.6 when it bounces.
    private func panProgress(translationX: CGFloat) -> CGFloat {
        let delta: CGFloat
        if visible {
            delta = originalPoint.x != 0 ? (translationX + originalPoint.x) / originalPoint.x : 0
        } else {
            delta = translationX / view.frame.size.width
        }
        return min(abs(delta), 1.6)
    }

    /// The scales and alphas of a pan at `progress`. Pure: reads the configuration, touches no view.
    func panFrame(progress: CGFloat) -> PanFrame {
        var contentScale = scaleContentView ? 1 - ((1 - contentViewScaleValue) * progress) : 1
        var backgroundScale = backgroundTransformScale - (0.7 * progress)
        var menuScale = 1.5 - (0.5 * progress)

        if !bouncesHorizontally {
            contentScale = max(contentScale, contentViewScaleValue)
            backgroundScale = max(backgroundScale, 1.0)
            menuScale = max(menuScale, 1.0)
        }

        return PanFrame(contentScale: contentScale > 1 ? 1 - (contentScale - 1) : contentScale,
                        contentAlpha: 1 - (1 - contentViewFadeOutAlpha) * progress,
                        menuScale: scaleMenuView ? menuScale : nil,
                        menuAlpha: fadeMenuView ? progress : nil,
                        backgroundScale: scaleBackgroundImageView ? max(backgroundScale, 1) : nil)
    }

    private func applyToMenuAndBackground(_ frame: PanFrame) {
        if let menuAlpha = frame.menuAlpha {
            menuViewContainer.alpha = menuAlpha
        }
        contentViewContainer.alpha = frame.contentAlpha
        if let backgroundScale = frame.backgroundScale {
            backgroundImageView?.transform = CGAffineTransform(scaleX: backgroundScale, y: backgroundScale)
        }
        if let menuScale = frame.menuScale {
            menuViewContainer.transform = CGAffineTransform(scaleX: menuScale, y: menuScale)
        }
    }

    /// Keeps the content within one screen width, and without bounces stops an open menu from being dragged past half the content.
    private func clampedPanTranslationX(_ translationX: CGFloat) -> CGFloat {
        var translationX = translationX
        if !bouncesHorizontally, visible {
            if contentViewContainer.frame.origin.x > contentViewContainer.frame.size.width / 2.0 {
                translationX = min(0.0, translationX)
            }
            if contentViewContainer.frame.origin.x < -(contentViewContainer.frame.size.width / 2.0) {
                translationX = max(0.0, translationX)
            }
        }
        return min(max(translationX, -view.bounds.width), view.bounds.width)
    }

    /// Sends willShow for the menu a pan from the closed position starts to reveal, once per pan.
    private func notifyWillShowOnce(translationX: CGFloat) {
        guard !sideMenuDelegateNotify else { return }
        sideMenuDelegateNotify = true
        guard !visible else { return }
        if translationX > 0, let leftMenuViewController {
            delegate?.sideMenu?(self, willShowMenuViewController: leftMenuViewController)
        } else if translationX < 0, let rightMenuViewController {
            delegate?.sideMenu?(self, willShowMenuViewController: rightMenuViewController)
        }
    }

    /// Dragging toward a side with no menu puts the content back at rest.
    private func snapBackIfNoMenuOnThatSide() {
        let originX = contentViewContainer.frame.origin.x
        if (leftMenuViewController == nil && originX > 0) || (rightMenuViewController == nil && originX < 0) {
            contentViewContainer.transform = .identity
            contentViewContainer.frame = view.bounds
            menuState = .hidden
        }
    }

    private func recognizerEnded(_ recognizer: UIPanGestureRecognizer) {
        sideMenuDelegateNotify = false
        let panStartState = menuStateAtPanStart
        if panMinimumOpenThreshold > 0, (contentViewContainer.frame.origin.x < 0 && contentViewContainer.frame.origin.x > -CGFloat(panMinimumOpenThreshold)) ||
            (contentViewContainer.frame.origin.x > 0 && contentViewContainer.frame.origin.x < CGFloat(panMinimumOpenThreshold))
        {
            hideMenuViewControllerAnimated(true, panStartState: panStartState)
        } else if contentViewContainer.frame.origin.x == 0 {
            hideMenuViewControllerAnimated(false, panStartState: panStartState)
        } else {
            if recognizer.velocity(in: view).x > 0 {
                if contentViewContainer.frame.origin.x < 0 {
                    hideMenuViewControllerAnimated(true, panStartState: panStartState)
                } else {
                    if leftMenuViewController != nil {
                        showMenuViewController(left: true, panStartState: panStartState)
                    }
                }
            } else {
                if contentViewContainer.frame.origin.x < 20 {
                    if rightMenuViewController != nil {
                        showMenuViewController(left: false, panStartState: panStartState)
                    }
                } else {
                    hideMenuViewControllerAnimated(true, panStartState: panStartState)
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
