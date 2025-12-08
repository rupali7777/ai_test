import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    private var bridge: LlamaBridge?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        // Set up MethodChannel
        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
        let llamaChannel = FlutterMethodChannel(
            name: "com.llmchat.llm_chat/llama",
            binaryMessenger: controller.binaryMessenger
        )

        bridge = LlamaBridge()

        llamaChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self, let bridge = self.bridge else {
                result(FlutterError(code: "UNAVAILABLE", message: "Bridge not initialized", details: nil))
                return
            }

            switch call.method {
            case "loadModel":
                guard let args = call.arguments as? [String: Any],
                      let path = args["path"] as? String,
                      let contextLength = args["contextLength"] as? Int,
                      let threads = args["threads"] as? Int else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
                    return
                }

                DispatchQueue.global(qos: .userInitiated).async {
                    let success = bridge.loadModel(
                        path: path,
                        contextLength: Int32(contextLength),
                        threads: Int32(threads)
                    )
                    DispatchQueue.main.async {
                        result(success)
                    }
                }

            case "generate":
                guard let args = call.arguments as? [String: Any],
                      let prompt = args["prompt"] as? String,
                      let maxTokens = args["maxTokens"] as? Int,
                      let temperature = args["temperature"] as? Double else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
                    return
                }

                DispatchQueue.global(qos: .userInitiated).async {
                    let response = bridge.generate(
                        prompt: prompt,
                        maxTokens: Int32(maxTokens),
                        temperature: Float(temperature)
                    )
                    DispatchQueue.main.async {
                        result(response)
                    }
                }

            case "stopGeneration":
                bridge.stopGeneration()
                result(nil)

            case "freeModel":
                DispatchQueue.global(qos: .userInitiated).async {
                    bridge.freeModel()
                    DispatchQueue.main.async {
                        result(nil)
                    }
                }

            case "isModelLoaded":
                let loaded = bridge.isModelLoaded()
                result(loaded)

            case "getContextLength":
                let length = bridge.getContextLength()
                result(Int(length))

            case "getVersion":
                let version = bridge.getVersion()
                result(version)

            default:
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
