import Flutter
import StoreKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // 既存の有料購入者を自動判別するため、Apple 公式の初回ダウンロード版番号（originalAppVersion）を返す
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RunbikeStoreReceipt") {
      let channel = FlutterMethodChannel(
        name: "runbike/store_receipt",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        guard call.method == "getOriginalAppVersion" else {
          result(FlutterMethodNotImplemented)
          return
        }
        if #available(iOS 16.0, *) {
          Task {
            do {
              let verification = try await AppTransaction.shared
              // テスト環境（審査・TestFlight）の値は本当の購入記録ではないので使わない
              if case .verified(let tx) = verification, tx.environment == .production {
                DispatchQueue.main.async { result(tx.originalAppVersion) }
              } else {
                DispatchQueue.main.async { result(nil) }
              }
            } catch {
              DispatchQueue.main.async { result(nil) }
            }
          }
        } else {
          result(nil)
        }
      }
    }
  }
}
