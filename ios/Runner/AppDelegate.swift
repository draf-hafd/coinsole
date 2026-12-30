import Flutter
import UIKit
import Vision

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
    FlutterMethodChannel(
      name: "coinsole/text_recognition",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "recognize", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let response = AppDelegate.recognizeText(at: path)
        DispatchQueue.main.async { result(response) }
      }
    }
  }

  private static func recognizeText(at path: String) -> Any {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    // Singkatan item dan kode toko tidak boleh "dibetulkan".
    request.usesLanguageCorrection = false
    do {
      try VNImageRequestHandler(url: URL(fileURLWithPath: path)).perform([request])
    } catch {
      return FlutterError(code: "unreadable", message: error.localizedDescription, details: nil)
    }
    let observations = request.results as? [VNRecognizedTextObservation] ?? []
    return observations.compactMap { observation -> [String: Any]? in
      guard let text = observation.topCandidates(1).first?.string else { return nil }
      // Titik nol Vision ada di kiri bawah; kanal memakai kiri atas.
      let box = observation.boundingBox
      return [
        "text": text,
        "left": Double(box.minX),
        "top": Double(1 - box.maxY),
        "right": Double(box.maxX),
        "bottom": Double(1 - box.minY),
      ]
    }
  }
}
