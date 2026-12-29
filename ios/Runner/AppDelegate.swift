import Flutter
import StoreKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var aiBgTaskId: UIBackgroundTaskIdentifier = .invalid
  private var aiBgChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // 注册AppIntents桥接插件
    if #available(iOS 13.0, *) {
      let controller = window?.rootViewController as! FlutterViewController
      let registrar = self.registrar(forPlugin: "AppIntentsBridge")
      if let registrar = registrar {
        AppIntentsBridge.register(with: registrar)
      }
    }

    // 设置通知中心代理
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }

    // 设置日志插件
    let controller = window?.rootViewController as! FlutterViewController
    let loggerChannel = FlutterMethodChannel(
      name: "com.beecount.logger",
      binaryMessenger: controller.binaryMessenger
    )
    LoggerPlugin.setup(channel: loggerChannel)

    // AI 任务后台宽限期桥接（约 25-30 秒，到期前通知 Dart 保留队列回前台续跑）
    let bgChannel = FlutterMethodChannel(
      name: "com.tntlikely.beecount/ai_task_bg",
      binaryMessenger: controller.binaryMessenger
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
      binaryMessenger: controller.binaryMessenger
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
      binaryMessenger: controller.binaryMessenger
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

    // 测试日志
    LoggerPlugin.info(tag: "AppDelegate", message: "日志系统已初始化")

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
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

  private func clearNotificationBadge() {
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
