//
//  AKSideMenu+MotionEffects.swift
//  AKSideMenu
//

import UIKit

/// The parallax effects on the menu and the content.
extension AKSideMenu {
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
}
