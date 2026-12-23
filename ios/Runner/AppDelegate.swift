import Flutter
import StoreKit
import UIKit
import UserNotifications

@available(iOS 13.0, *)
private final class StorefrontObserver: NSObject, SKPaymentTransactionObserver {
  private let channel: FlutterMethodChannel

  init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
    // 交易处理由 in_app_purchase 插件接管，此处仅监听店面切换。
  }

  func paymentQueueDidChangeStorefront(_ queue: SKPaymentQueue) {
    let code = queue.storefront?.countryCode
    DispatchQueue.main.async {
      self.channel.invokeMethod("storefrontChanged", arguments: code)
    }
  }
}

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var storefrontObserver: AnyObject?

  deinit {
    if #available(iOS 13.0, *), let observer = storefrontObserver as? SKPaymentTransactionObserver {
      SKPaymentQueue.default().remove(observer)
    }
  }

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

      // 注册 App Store 店面地区查询通道（仅用于渠道合规门控）
      let storefrontChannel = FlutterMethodChannel(
        name: "com.beecount.storefront",
        binaryMessenger: controller.binaryMessenger
      )
      storefrontChannel.setMethodCallHandler { call, result in
        if call.method == "getStorefrontCountryCode" {
          result(SKPaymentQueue.default().storefront?.countryCode)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
      let observer = StorefrontObserver(channel: storefrontChannel)
      storefrontObserver = observer
      SKPaymentQueue.default().add(observer)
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
