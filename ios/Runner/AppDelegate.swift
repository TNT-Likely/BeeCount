import Flutter
import StoreKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var aiBgTaskId: UIBackgroundTaskIdentifier = .invalid
  private var aiBgChannel: FlutterMethodChannel?
  private var flutterConfigured = false
  private var observerInstalled = false
  var backgroundEngine: FlutterEngine?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 设置通知中心代理
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }

    installObserversIfNeeded()

    if let controller = window?.rootViewController as? FlutterViewController {
      configureFlutterIfNeeded(with: controller)
    } else if application.applicationState == .background {
      configureBackgroundEngineIfNeeded()
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    let config = UISceneConfiguration(
      name: "Default Configuration",
      sessionRole: connectingSceneSession.role
    )
    config.delegateClass = SceneDelegate.self
    config.storyboard = UIStoryboard(name: "Main", bundle: nil)
    return config
  }

  func configureFlutterIfNeeded(with controller: FlutterViewController) {
    if flutterConfigured { return }
    flutterConfigured = true

    GeneratedPluginRegistrant.register(with: self)

    if #available(iOS 13.0, *) {
      if let registrar = self.registrar(forPlugin: "AppIntentsBridge") {
        AppIntentsBridge.register(with: registrar)
      }
    }

    setupPlatformChannels(messenger: controller.binaryMessenger)
    LoggerPlugin.info(tag: "AppDelegate", message: "日志系统已初始化")
  }

  private func configureBackgroundEngineIfNeeded() {
    if flutterConfigured { return }
    flutterConfigured = true

    let engine = FlutterEngine(name: "beecount_background_engine")
    engine.run()
    backgroundEngine = engine

    GeneratedPluginRegistrant.register(with: engine)

    if #available(iOS 13.0, *) {
      if let registrar = engine.registrar(forPlugin: "AppIntentsBridge") {
        AppIntentsBridge.register(with: registrar)
      }
    }

    setupPlatformChannels(messenger: engine.binaryMessenger)
    LoggerPlugin.info(tag: "AppDelegate", message: "后台引擎与日志系统已初始化")
  }

  private func setupPlatformChannels(messenger: FlutterBinaryMessenger) {
    let loggerChannel = FlutterMethodChannel(
      name: "com.beecount.logger",
      binaryMessenger: messenger
    )
    LoggerPlugin.setup(channel: loggerChannel)

    // AI 任务后台宽限期桥接（约 25-30 秒，到期前通知 Dart 保留队列回前台续跑）
    let bgChannel = FlutterMethodChannel(
      name: "com.tntlikely.beecount/ai_task_bg",
      binaryMessenger: messenger
    )
    self.aiBgChannel = bgChannel
    bgChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "startOrUpdate":
        self.beginAiBackgroundTask()
        result(nil)
      case "stop":
        self.endAiBackgroundTask()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    FlutterMethodChannel(
      name: "com.beecount.device_time_zone",
      binaryMessenger: messenger
    ).setMethodCallHandler { call, result in
      guard call.method == "identifier" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(TimeZone.autoupdatingCurrent.identifier)
    }

    // StoreKit Storefront 国家/地区码桥接（用于区分 Apple App Store 国区与海外区）
    FlutterMethodChannel(
      name: "com.tntlikely.beecount/storefront",
      binaryMessenger: messenger
    ).setMethodCallHandler { call, result in
      guard call.method == "getCountryCode" else {
        result(FlutterMethodNotImplemented)
        return
      }
      if let code = SKPaymentQueue.default().storefront?.countryCode, !code.isEmpty {
        result(code)
        return
      }
      if #available(iOS 15.0, *) {
        Task {
          let rawCode = await Storefront.current?.countryCode
          let code = (rawCode?.isEmpty == false) ? rawCode : nil
          DispatchQueue.main.async {
            result(code)
          }
        }
      } else {
        result(nil)
      }
    }
  }

  private func installObserversIfNeeded() {
    if observerInstalled { return }
    observerInstalled = true
    // 监听 iCloud 日志（从插件模块发送）
    NotificationCenter.default.addObserver(
      forName: NSNotification.Name("ICloudLog"),
      object: nil,
      queue: .main
    ) { notification in
      if let message = notification.userInfo?["message"] as? String {
        LoggerPlugin.info(tag: "iCloud", message: message)
      }
    }
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    clearNotificationBadge()
  }

  private func beginAiBackgroundTask() {
    if aiBgTaskId != .invalid { return }
    aiBgTaskId = UIApplication.shared.beginBackgroundTask(withName: "BeeCountAiTask") { [weak self] in
      guard let self = self else { return }
      self.aiBgChannel?.invokeMethod("onBackgroundExpiring", arguments: nil)
      self.endAiBackgroundTask()
    }
  }

  private func endAiBackgroundTask() {
    if aiBgTaskId != .invalid {
      UIApplication.shared.endBackgroundTask(aiBgTaskId)
      aiBgTaskId = .invalid
    }
  }

  func clearNotificationBadge() {
    if #available(iOS 16.0, *) {
      UNUserNotificationCenter.current().setBadgeCount(0) { error in
        if let error = error {
          LoggerPlugin.info(tag: "AppDelegate", message: "清除通知角标失败: \(error.localizedDescription)")
        }
      }
    } else {
      UIApplication.shared.applicationIconBadgeNumber = 0
    }
  }

  // 前台显示通知
  @available(iOS 10.0, *)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    // 前台保留横幅和声音，避免正在使用 App 时重新留下未读角标。
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .sound])
    } else {
      completionHandler([.alert, .sound])
    }
  }

  // 处理通知点击
  @available(iOS 10.0, *)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    clearNotificationBadge()
    completionHandler()
  }
}

@available(iOS 13.0, *)
@objc class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  private var launchShortcut: UIApplicationShortcutItem?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene,
          let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
      return
    }

    if let engine = appDelegate.backgroundEngine {
      let window = UIWindow(windowScene: windowScene)
      window.rootViewController = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
      self.window = window
      appDelegate.window = window
      window.makeKeyAndVisible()
    } else {
      if self.window == nil {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = storyboard.instantiateInitialViewController()
        self.window = window
      }
      appDelegate.window = self.window
      if let controller = self.window?.rootViewController as? FlutterViewController {
        appDelegate.configureFlutterIfNeeded(with: controller)
      }
      self.window?.makeKeyAndVisible()
    }

    launchShortcut = connectionOptions.shortcutItem
    if !connectionOptions.urlContexts.isEmpty {
      forwardOpenURLContexts(connectionOptions.urlContexts, to: appDelegate)
    }
    for activity in connectionOptions.userActivities {
      _ = appDelegate.application(
        UIApplication.shared,
        continue: activity,
        restorationHandler: { _ in }
      )
    }
  }

  func sceneDidBecomeActive(_ scene: UIScene) {
    (UIApplication.shared.delegate as? AppDelegate)?.clearNotificationBadge()
    if let item = launchShortcut {
      launchShortcut = nil
      _ = forwardShortcut(item)
    }
  }

  func windowScene(
    _ windowScene: UIWindowScene,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    completionHandler(forwardShortcut(shortcutItem))
  }

  private func forwardShortcut(_ item: UIApplicationShortcutItem) -> Bool {
    // quick_actions_ios 通过 FlutterAppDelegate 接收事件，不会回调 UIKit 的完成闭包。
    let app = UIApplication.shared
    let dispatched: Void? = app.delegate?.application?(
      app, performActionFor: item, completionHandler: { _ in }
    )
    return dispatched != nil
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
    forwardOpenURLContexts(URLContexts, to: appDelegate)
  }

  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
    _ = appDelegate.application(
      UIApplication.shared,
      continue: userActivity,
      restorationHandler: { _ in }
    )
  }

  private func forwardOpenURLContexts(
    _ urlContexts: Set<UIOpenURLContext>,
    to appDelegate: AppDelegate
  ) {
    for context in urlContexts {
      var options: [UIApplication.OpenURLOptionsKey: Any] = [:]
      if let sourceApp = context.options.sourceApplication {
        options[.sourceApplication] = sourceApp
      }
      if let annotation = context.options.annotation {
        options[.annotation] = annotation
      }
      options[.openInPlace] = context.options.openInPlace
      _ = appDelegate.application(UIApplication.shared, open: context.url, options: options)
    }
  }
}
