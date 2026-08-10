import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var widgetChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "com.habitquest.app/widgets",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    widgetChannel = channel
    channel.setMethodCallHandler { call, result in
      guard call.method == "writeSnapshot" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let arguments = call.arguments as? [String: Any],
        let schemaVersion = arguments["schemaVersion"] as? Int,
        schemaVersion == 1,
        let snapshot = arguments["snapshot"] as? String,
        let defaults = UserDefaults(suiteName: "group.com.habitquest.app")
      else {
        result(
          FlutterError(
            code: "invalid_snapshot",
            message: "Unsupported widget snapshot",
            details: nil
          )
        )
        return
      }
      defaults.set(snapshot, forKey: "snapshot_v1")
      WidgetCenter.shared.reloadTimelines(ofKind: "HabitQuestDailyWidget")
      result(nil)
    }
  }
}
