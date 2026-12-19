//
//  AKSideMenu+Presentation.swift
//  AKSideMenu
//

import UIKit

/// Showing and hiding the menus, and installing the child controllers.
extension AKSideMenu {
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

        UIView.animate(withDuration: animationDuration) {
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
        } completion: { _ in
            menuViewController.endAppearanceTransition()

            // Hidden (or switched) while animating: this show is stale.
            guard self.menuState == shownState else { return }
            self.addContentViewControllerMotionEffects()
            if !wasShown {
                self.delegate?.sideMenu?(self, didShowMenuViewController: menuViewController)
            }
        }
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
        let visibleMenuViewController: UIViewController?
        if panStartState == .hidden {
            // A pan from closed reports the hide for the menu its willShow announced, or none.
            visibleMenuViewController = menuAnnouncedByPan
        } else {
            visibleMenuViewController = (panStartState ?? menuState) == .right ? rightMenuViewController : leftMenuViewController
        }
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
            if !visible, let viewController = visibleMenuViewController {
                delegate?.sideMenu?(self, didHideMenuViewController: viewController)
            }
        }

        if animated {
            UIView.animate(withDuration: animationDuration, animations: animationBlock) { _ in
                completionBlock()
            }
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
}
