# Changelog

## [Unreleased](https://github.com/dogo/AKSideMenu/tree/HEAD)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.4.5...HEAD)

**Breaking changes:**

- Minimum deployment target is now iOS 15.0.
- CocoaPods support removed. Use Swift Package Manager (or Carthage).
- Example apps use the UIScene life cycle, required by Xcode 27.

**Fixed bugs:**

- App Freeze when sideMenuController is not in hierarchy. [\#71](https://github.com/dogo/AKSideMenu/issues/71)

## [1.4.5](https://github.com/dogo/AKSideMenu/tree/1.4.5) (2019-11-20)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.4.4...1.4.5)

**Closed issues:**

- Thread 1: EXC\_BAD\_INSTRUCTION \(code=EXC\_I386\_INVOP, subcode=0x0\) in preferredStatusBarStyle method [\#68](https://github.com/dogo/AKSideMenu/issues/68)
- didHideMenuViewController is never called [\#62](https://github.com/dogo/AKSideMenu/issues/62)
- need swift 5 support [\#58](https://github.com/dogo/AKSideMenu/issues/58)
- Failed to verify bitcode in AKSideMenu.framework [\#55](https://github.com/dogo/AKSideMenu/issues/55)

## [1.4.4](https://github.com/dogo/AKSideMenu/tree/1.4.4) (2019-05-22)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.4.3...1.4.4)

**Fixed bugs:**

- didHideMenuViewController delegate is never called. [\#53](https://github.com/dogo/AKSideMenu/issues/53)
- Calling variable sideMenuViewController in UIViewController extension freezes the app when it is not in view heirarchy [\#47](https://github.com/dogo/AKSideMenu/issues/47)

**Closed issues:**

- space at top right and left corner of  navigation bar  while using aksidemenu [\#60](https://github.com/dogo/AKSideMenu/issues/60)
- ContentViewCornerRadius is available? [\#57](https://github.com/dogo/AKSideMenu/issues/57)
- Sidemenu stuck in swipe [\#50](https://github.com/dogo/AKSideMenu/issues/50)
- How to Pass an object from RootViewController to contentViewController [\#49](https://github.com/dogo/AKSideMenu/issues/49)
- Instance member 'autoresizingMask' cannot be used on type 'UIView' [\#48](https://github.com/dogo/AKSideMenu/issues/48)
- How to show side menu from Other view controller ? [\#36](https://github.com/dogo/AKSideMenu/issues/36)

## [1.4.3](https://github.com/dogo/AKSideMenu/tree/1.4.3) (2019-01-06)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.4.2...1.4.3)

**Closed issues:**

- Manage corner spaces. [\#45](https://github.com/dogo/AKSideMenu/issues/45)
- Image on BackgroundImageView is not showing up [\#44](https://github.com/dogo/AKSideMenu/issues/44)
- Get the position/frame of content View controller when side menu is opened [\#43](https://github.com/dogo/AKSideMenu/issues/43)
- Black bar in iOS11 devices [\#35](https://github.com/dogo/AKSideMenu/issues/35)

## [1.4.2](https://github.com/dogo/AKSideMenu/tree/1.4.2) (2018-09-22)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.4.1...1.4.2)

**Closed issues:**

- how to call side menu over the context..? [\#40](https://github.com/dogo/AKSideMenu/issues/40)
- Unexpectedly found nil [\#39](https://github.com/dogo/AKSideMenu/issues/39)
- how to support arabaic language? [\#38](https://github.com/dogo/AKSideMenu/issues/38)
-  interactivePopGestureRecognizerEnabled - Make Disable [\#37](https://github.com/dogo/AKSideMenu/issues/37)
- UI blocker [\#26](https://github.com/dogo/AKSideMenu/issues/26)

## [1.4.1](https://github.com/dogo/AKSideMenu/tree/1.4.1) (2017-12-05)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.4.0...1.4.1)

**Fixed bugs:**

- How to disable "swipe gesture" on rightViewController? [\#22](https://github.com/dogo/AKSideMenu/issues/22)

**Closed issues:**

- ios 11 A white bar appears on the navigation bar [\#34](https://github.com/dogo/AKSideMenu/issues/34)
- Right Side menu Images [\#32](https://github.com/dogo/AKSideMenu/issues/32)
- ContentViewContainer invisible after rotation [\#31](https://github.com/dogo/AKSideMenu/issues/31)
- White space on top of scaled ContentViewController [\#29](https://github.com/dogo/AKSideMenu/issues/29)
- Swift 4 support [\#27](https://github.com/dogo/AKSideMenu/issues/27)
- pop to view controller [\#24](https://github.com/dogo/AKSideMenu/issues/24)

**Merged pull requests:**

- Remove add content button [\#33](https://github.com/dogo/AKSideMenu/pull/33) ([islamovic](https://github.com/islamovic))
- Adding new property: corner radius for contentview [\#30](https://github.com/dogo/AKSideMenu/pull/30) ([Yoloabdo](https://github.com/Yoloabdo))
- Create CODE\_OF\_CONDUCT.md [\#28](https://github.com/dogo/AKSideMenu/pull/28) ([dogo](https://github.com/dogo))

## [1.4.0](https://github.com/dogo/AKSideMenu/tree/1.4.0) (2017-09-27)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.3.5...1.4.0)

**Implemented enhancements:**

- Add support for simultaneous gesture recognitions [\#21](https://github.com/dogo/AKSideMenu/pull/21) ([mrylmz](https://github.com/mrylmz))

**Closed issues:**

- App Freezing when using on Xcode and normally crash [\#25](https://github.com/dogo/AKSideMenu/issues/25)
- Unwind segue error [\#23](https://github.com/dogo/AKSideMenu/issues/23)
- Pan gesture issue with MKMapView inside contentViewController [\#20](https://github.com/dogo/AKSideMenu/issues/20)
- Still crashing a little [\#18](https://github.com/dogo/AKSideMenu/issues/18)

## [1.3.5](https://github.com/dogo/AKSideMenu/tree/1.3.5) (2017-02-22)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.3.3...1.3.5)

**Fixed bugs:**

- Status bar issue [\#17](https://github.com/dogo/AKSideMenu/issues/17)

**Merged pull requests:**

- Avoiding forced unwraps [\#19](https://github.com/dogo/AKSideMenu/pull/19) ([CodeReaper](https://github.com/CodeReaper))

## [1.3.3](https://github.com/dogo/AKSideMenu/tree/1.3.3) (2017-02-01)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.3.2...1.3.3)

**Merged pull requests:**

- Carthage support [\#15](https://github.com/dogo/AKSideMenu/pull/15) ([bitomule](https://github.com/bitomule))

## [1.3.2](https://github.com/dogo/AKSideMenu/tree/1.3.2) (2017-01-26)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.3.1...1.3.2)

**Closed issues:**

- AKSideMenu for Objective C [\#11](https://github.com/dogo/AKSideMenu/issues/11)
- How to decrease or increase size of contentView?  [\#10](https://github.com/dogo/AKSideMenu/issues/10)

**Merged pull requests:**

- Allow creating derived classes. [\#14](https://github.com/dogo/AKSideMenu/pull/14) ([CodeReaper](https://github.com/CodeReaper))
- changed weak self to unowned [\#12](https://github.com/dogo/AKSideMenu/pull/12) ([nschucky](https://github.com/nschucky))

## [1.3.1](https://github.com/dogo/AKSideMenu/tree/1.3.1) (2016-12-05)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.3.0...1.3.1)

**Closed issues:**

- Error if there is not rightMenuViewController [\#9](https://github.com/dogo/AKSideMenu/issues/9)
- Improvement to make RightSide Menu as optional [\#7](https://github.com/dogo/AKSideMenu/issues/7)
- Issue with modals [\#6](https://github.com/dogo/AKSideMenu/issues/6)

## [1.3.0](https://github.com/dogo/AKSideMenu/tree/1.3.0) (2016-11-21)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.2...1.3.0)

**Closed issues:**

- How to use only left view controller [\#5](https://github.com/dogo/AKSideMenu/issues/5)
- Need swift 2.3 support [\#4](https://github.com/dogo/AKSideMenu/issues/4)

**Merged pull requests:**

- Update AKSideMenu.swift [\#8](https://github.com/dogo/AKSideMenu/pull/8) ([shimbetov](https://github.com/shimbetov))

## [1.2](https://github.com/dogo/AKSideMenu/tree/1.2) (2016-09-15)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.1.1...1.2)

**Closed issues:**

- Swift 3 Support [\#3](https://github.com/dogo/AKSideMenu/issues/3)
- Can't use extension. [\#1](https://github.com/dogo/AKSideMenu/issues/1)

## [1.1.1](https://github.com/dogo/AKSideMenu/tree/1.1.1) (2016-08-29)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.1...1.1.1)

## [1.1](https://github.com/dogo/AKSideMenu/tree/1.1) (2016-06-10)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/1.0...1.1)

## [1.0](https://github.com/dogo/AKSideMenu/tree/1.0) (2016-06-09)

[Full Changelog](https://github.com/dogo/AKSideMenu/compare/5b39bb98aea3e1bff5ac762b7003261824c14be5...1.0)



\* *This Changelog was automatically generated by [github_changelog_generator](https://github.com/github-changelog-generator/github-changelog-generator)*
