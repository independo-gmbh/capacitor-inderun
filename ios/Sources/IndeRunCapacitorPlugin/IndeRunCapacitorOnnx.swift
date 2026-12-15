import Foundation
import IndeRunContracts
import IndeRunCore
import IndeRunNeuralSpeech

/// Opt-in ONNX Runtime for the iOS plugin.
///
/// inderun 0.6 moved its ONNX providers out of the IndeRun Swift package into the separate
/// `inderun-onnx-swift` package (independo-gmbh/inderun#313), so this plugin no longer links ONNX
/// Runtime. An app that wants ONNX on iOS adds that package itself and installs these factories,
/// typically in `application(_:didFinishLaunchingWithOptions:)`, before JavaScript calls
/// `configure()`:
///
/// ```swift
/// import IndeRunCapacitorPlugin
/// import IndeRunOnnxProviders
///
/// IndeRunCapacitorOnnx.install(
///     text: { options in
///         let provider = OnnxRuntimeAppleProvider(
///             options: OnnxProviderOptions(
///                 id: options.id ?? OnnxRuntimeAppleProvider.defaultId,
///                 modelPackage: options.modelPackage,
///                 timeout: options.timeout
///             )
///         )
///         return IndeRunCapacitorOnnx.OwnedProvider(provider: provider, close: { await provider.close() })
///     },
///     speech: { OnnxNeuralSpeechRuntime() }
/// )
/// ```
///
/// The factories are read on every `configure()`, which calls them once per entry. Whatever they
/// return belongs to that configuration: the bridge closes it after the engine it was registered
/// with, when the next `configure()`, `close()` or the plugin's teardown replaces it, or at once when
/// the configuration is refused. Without the matching factory, an `onnx` entry or a `neuralSpeech`
/// entry on the `onnx` runtime (the default) makes `configure()` reject with an `Unavailable` error;
/// it is never dropped.
public enum IndeRunCapacitorOnnx {
    /// An `onnx` entry of `configure()`, decoded into the arguments `OnnxProviderOptions` takes.
    public struct TextOptions: Sendable {
        /// The provider id the entry sets; `nil` asks for the provider's own default,
        /// `OnnxRuntimeAppleProvider.defaultId`.
        public let id: String?
        /// The model package the entry describes.
        public let modelPackage: ModelPackage
        /// The entry's `timeoutMs`, if it sets one.
        public let timeout: Duration?

        init(id: String?, modelPackage: ModelPackage, timeout: Duration?) {
            self.id = id
            self.modelPackage = modelPackage
            self.timeout = timeout
        }
    }

    /// A provider a text factory built, with the closer that releases what it loads.
    ///
    /// `ProviderAdapter` has no `close()`, and upstream's `IndeRun.close()` closes no provider an
    /// application registered, so the factory hands the closer over with the provider.
    public struct OwnedProvider: Sendable {
        public let provider: any ProviderAdapter
        public let close: @Sendable () async -> Void

        public init(provider: any ProviderAdapter, close: @escaping @Sendable () async -> Void) {
            self.provider = provider
            self.close = close
        }
    }

    /// Builds the provider for one `onnx` entry. A thrown error rejects `configure()`.
    public typealias TextFactory = @Sendable (TextOptions) throws -> OwnedProvider

    /// Builds the runtime for one `neuralSpeech` entry on the `onnx` runtime. The bridge wraps it in
    /// a `NeuralSpeechProvider` and closes the runtime with the configuration. A thrown error
    /// rejects `configure()`.
    public typealias SpeechRuntimeFactory = @Sendable () throws -> any NeuralSpeechRuntime

    /// Installs the factories every later `configure()` uses, replacing both of any installed
    /// before. A `nil` factory leaves its entries refused. Configurations already in place keep
    /// what they were built with.
    public static func install(text: TextFactory? = nil, speech: SpeechRuntimeFactory? = nil) {
        storage.set(Factories(text: text, speech: speech))
    }

    struct Factories: Sendable {
        let text: TextFactory?
        let speech: SpeechRuntimeFactory?
    }

    /// The factories installed now, read once per `configure()` so one configuration never mixes
    /// two installs.
    static var installed: Factories {
        storage.get()
    }

    private static let storage = Storage()

    private final class Storage: @unchecked Sendable {
        private let lock = NSLock()
        private var factories = Factories(text: nil, speech: nil)

        func get() -> Factories {
            lock.withLock { factories }
        }

        func set(_ newFactories: Factories) {
            lock.withLock { factories = newFactories }
        }
    }
}
