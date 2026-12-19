//
//  SceneDelegate.swift
//  AKSideMenuSimple
//
//  Copyright © 2016 AnyKey Entertainment. All rights reserved.
//

import AKSideMenu
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo _: UISceneSession,
               options _: UIScene.ConnectionOptions)
    {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = buildController()
        window.makeKeyAndVisible()
        self.window = window
    }

    private func buildController() -> UIViewController {
        // Create content and menu controllers
        let navigationController = UINavigationController(rootViewController: FirstViewController())
        let leftMenuViewController = LeftMenuViewController()
        let rightMenuViewController = RightMenuViewController()

        // Create sideMenuController
        let sideMenuViewController = AKSideMenu(contentViewController: navigationController,
                                                leftMenuViewController: leftMenuViewController,
                                                rightMenuViewController: rightMenuViewController)

        // Configure sideMenuController
        sideMenuViewController.backgroundImage = UIImage(named: "Stars")
        sideMenuViewController.menuPreferredStatusBarStyle = .lightContent
        sideMenuViewController.delegate = self
        sideMenuViewController.contentViewShadowColor = .black
        sideMenuViewController.contentViewShadowOffset = .zero
        sideMenuViewController.contentViewShadowOpacity = 0.6
        sideMenuViewController.contentViewShadowRadius = 12
        sideMenuViewController.contentViewShadowEnabled = true
        return sideMenuViewController
    }
}

extension SceneDelegate: AKSideMenuDelegate {
    public func sideMenu(_: AKSideMenu, willShowMenuViewController menuViewController: UIViewController) {
        debugPrint("willShowMenuViewController", menuViewController)
    }

    public func sideMenu(_: AKSideMenu, didShowMenuViewController menuViewController: UIViewController) {
        debugPrint("didShowMenuViewController", menuViewController)
    }

    public func sideMenu(_: AKSideMenu, willHideMenuViewController menuViewController: UIViewController) {
        debugPrint("willHideMenuViewController ", menuViewController)
    }

    public func sideMenu(_: AKSideMenu, didHideMenuViewController menuViewController: UIViewController) {
        debugPrint("didHideMenuViewController", menuViewController)
    }
}
