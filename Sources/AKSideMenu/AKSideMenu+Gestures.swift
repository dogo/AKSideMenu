//
//  AKSideMenu+Gestures.swift
//  AKSideMenu
//

import UIKit

/// The pan gesture: its recognizer delegate, its states and its math.
extension AKSideMenu {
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
        if !bouncesHorizontally {
            contentScale = max(contentScale, contentViewScaleValue)
        }

        // The menu and background run from the look hide gives them to the open look (scale 1) show gives them.
        // The background stops at the open look; the menu goes past it only when the pan bounces.
        let openProgress = min(progress, 1)
        let backgroundScale = interpolate(from: backgroundTransformScale, to: 1, progress: openProgress)
        let menuScale = interpolate(from: closedMenuScale, to: 1, progress: bouncesHorizontally ? progress : openProgress)

        return PanFrame(contentScale: contentScale > 1 ? 1 - (contentScale - 1) : contentScale,
                        contentAlpha: 1 - (1 - contentViewFadeOutAlpha) * progress,
                        menuScale: scaleMenuView ? menuScale : nil,
                        menuAlpha: fadeMenuView ? progress : nil,
                        backgroundScale: scaleBackgroundImageView ? backgroundScale : nil)
    }

    // shortcut: only the transform's scale is followed; a rotation or translation in it is not, which needs a full transform interpolation.
    /// The menu's scale once hidden: hide applies `menuViewControllerTransformation`, or leaves the menu at scale 1.
    private var closedMenuScale: CGFloat {
        guard let transform = menuViewControllerTransformation else { return 1 }
        return sqrt(transform.a * transform.a + transform.c * transform.c)
    }

    private func interpolate(from start: CGFloat, to end: CGFloat, progress: CGFloat) -> CGFloat {
        start * (1 - progress) + end * progress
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
}
