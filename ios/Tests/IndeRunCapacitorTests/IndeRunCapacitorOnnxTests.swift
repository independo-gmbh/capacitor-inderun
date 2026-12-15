import XCTest
import Foundation
import IndeRunContracts
import IndeRunCore
import IndeRunNeuralSpeech
import IndeRunSwift
@testable import IndeRunCapacitorPlugin

/// Stands in for `OnnxRuntimeAppleProvider`, which this package can no longer link: registers under
/// the id the factory gives it and counts its closes.
private final class FakeOnnxTextProvider: ProviderAdapter, @unchecked Sendable {
    let id: String
    let options: IndeRunCapacitorOnnx.TextOptions
    private let lock = NSLock()
    private var closes = 0

    init(id: String, options: IndeRunCapacitorOnnx.TextOptions) {
        self.id = id
        self.options = options
    }

    var closeCount: Int { lock.withLock { closes } }

    func close() async {
        lock.withLock { closes += 1 }
    }

    func describe() -> ProviderDescriptor {
        ProviderDescriptor(
            cancel: .soft,
            id: id,
            limits: nil,
            model: options.modelPackage.id,
            privacy: nil,
            streamingStyle: nil,
            supports: ProviderSupports(
                multimodal: false,
                realtime: false,
                reasoningEvents: false,
                run: true,
                streaming: false,
                structuredOutput: false,
                tools: false
            ),
            taskCapabilities: nil,
            tasks: ["text_to_text"],
            transport: .inProcess,
            type: .local
        )
    }

    func capabilities(host: HostServices) async -> ProviderDynamicCapabilities {
        ProviderDynamicCapabilities(
            available: false,
            cancellationAvailable: nil,
            reason: "fake",
            streamingAvailable: nil,
            streamingUnavailableReason: nil,
            taskCapabilities: nil
        )
    }

    func run(request: TaskRequest, context: RunContext) async throws -> TaskResult {
        throw createUnavailable(message: "fake")
    }
}

/// Records what the installed factories were asked for and built.
private final class FactoryRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var textProviders: [FakeOnnxTextProvider] = []
    private var speechRuntimes: [FixtureNeuralSpeechRuntime] = []

    var texts: [FakeOnnxTextProvider] { lock.withLock { textProviders } }
    var runtimes: [FixtureNeuralSpeechRuntime] { lock.withLock { speechRuntimes } }

    /// The README's AppDelegate factory, with the fake in place of `OnnxRuntimeAppleProvider`.
    var text: IndeRunCapacitorOnnx.TextFactory {
        { [self] options in
            let provider = FakeOnnxTextProvider(id: options.id ?? "local.onnx.genai.apple", options: options)
            lock.withLock { textProviders.append(provider) }
            return IndeRunCapacitorOnnx.OwnedProvider(provider: provider, close: { await provider.close() })
        }
    }

    /// The README's speech factory, with the fixture runtime in place of `OnnxNeuralSpeechRuntime`.
    var speech: IndeRunCapacitorOnnx.SpeechRuntimeFactory {
        { [self] in
            let runtime = FixtureNeuralSpeechRuntime()
            lock.withLock { speechRuntimes.append(runtime) }
            return runtime
        }
    }
}

private struct FactoryFailure: Error {}

final class IndeRunCapacitorOnnxTests: XCTestCase {

    private let textPackage: [String: Any] = [
        "id": "phi-mini",
        "format": "onnx",
        "tasks": ["text_to_text"],
        "source": ["sourceType": "filesystem", "ref": "/nonexistent/inderun-capacitor-tests/phi-mini"]
    ]

    /// A speech package whose files are not there: enough to register, describe and probe a
    /// neural provider, never enough to load one.
    private let speechPackage: [String: Any] = [
        "id": "articulino",
        "format": "onnx",
        "version": "1.0.0",
        "tasks": ["text_to_speech"],
        "source": ["sourceType": "filesystem", "ref": "/nonexistent/inderun-capacitor-tests/articulino"],
        "speech": [
            "pipeline": "articulino",
            "sampleRate": 44100,
            "graphs": ["text": "text.onnx", "vocoder": "vocoder.onnx"],
            "voices": [["id": "lena", "name": "Lena", "locales": ["de-AT"], "file": "voices/lena.safetensors"]]
        ]
    ]

    private var coreAIPackage: [String: Any] {
        var package = speechPackage
        package["format"] = "coreai"
        return package
    }

    private var recorder = FactoryRecorder()

    // The factories are process-wide, like an AppDelegate's install: every test starts and ends
    // with none installed.
    override func setUp() {
        super.setUp()
        recorder = FactoryRecorder()
        IndeRunCapacitorOnnx.install(text: nil, speech: nil)
    }

    override func tearDown() {
        IndeRunCapacitorOnnx.install(text: nil, speech: nil)
        super.tearDown()
    }

    private func installBoth() {
        IndeRunCapacitorOnnx.install(text: recorder.text, speech: recorder.speech)
    }

    private func decodeOptions(_ json: [String: Any]) throws -> CapacitorRunOptions {
        let data = try JSONSerialization.data(withJSONObject: json)
        return try JSONDecoder().decode(CapacitorRunOptions.self, from: data)
    }

    private func makeRegistry(
        _ json: [String: Any],
        release: @escaping ([@Sendable () async -> Void]) -> Void = IndeRunCapacitorBridge.releaseInBackground
    ) throws -> BridgedRegistry {
        let options = try decodeOptions(json)
        return try IndeRunCapacitorBridge().makeRegistry(
            openAI: options.openAI,
            onnx: options.onnx,
            systemSpeech: options.systemSpeech,
            neuralSpeech: options.neuralSpeech,
            release: release
        )
    }

    private func providerIds(_ registry: BridgedRegistry) -> Set<String> {
        Set(registry.registry.list().map { $0.describe().id })
    }

    private func assertRefusedAsNotLinked(
        _ json: [String: Any],
        factory: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(try makeRegistry(json), file: file, line: line) { error in
            let contractError = toIndeRunException(error).toContractError()
            XCTAssertEqual(contractError.errorClass, .Unavailable, file: file, line: line)
            XCTAssertTrue(contractError.message.hasPrefix("ONNX Runtime is not linked on iOS"), contractError.message, file: file, line: line)
            XCTAssertTrue(contractError.message.contains("inderun-onnx-swift"), contractError.message, file: file, line: line)
            XCTAssertTrue(contractError.message.contains("IndeRunCapacitorOnnx \(factory) factory"), contractError.message, file: file, line: line)
        }
    }

    // MARK: - Without the factories

    func testRefusesAnOnnxTextModelWithoutTheTextFactory() {
        assertRefusedAsNotLinked(["onnx": ["modelPackage": textPackage]], factory: "text")

        // The speech factory alone does not serve a text entry.
        IndeRunCapacitorOnnx.install(speech: recorder.speech)
        assertRefusedAsNotLinked(["onnx": ["modelPackage": textPackage]], factory: "text")
    }

    func testRefusesNeuralSpeechOnTheDefaultRuntimeWithoutTheSpeechFactory() {
        assertRefusedAsNotLinked(["neuralSpeech": [["modelPackage": speechPackage]]], factory: "speech")
        assertRefusedAsNotLinked(["neuralSpeech": [["modelPackage": speechPackage, "runtime": "onnx"]]], factory: "speech")

        IndeRunCapacitorOnnx.install(text: recorder.text)
        assertRefusedAsNotLinked(["neuralSpeech": [["modelPackage": speechPackage]]], factory: "speech")
    }

    func testCoreAISpeechNeedsNoFactory() throws {
        let built = try makeRegistry(["neuralSpeech": [["modelPackage": coreAIPackage, "runtime": "coreai"]]])

        XCTAssertTrue(providerIds(built).contains("local.coreai.speech.apple:articulino"))
        XCTAssertEqual(built.owned.count, 1)

        // And an installed speech factory is not asked for a Core AI entry.
        installBoth()
        _ = try makeRegistry(["neuralSpeech": [["modelPackage": coreAIPackage, "runtime": "coreai"]]])
        XCTAssertTrue(recorder.runtimes.isEmpty)
    }

    func testARefusedOnnxSpeechEntryReleasesWhatWasBuiltBeforeIt() throws {
        IndeRunCapacitorOnnx.install(text: recorder.text)
        var released: [@Sendable () async -> Void] = []

        XCTAssertThrowsError(
            try makeRegistry(
                [
                    "onnx": ["modelPackage": textPackage],
                    "neuralSpeech": [["modelPackage": coreAIPackage, "runtime": "coreai"], ["modelPackage": speechPackage]]
                ],
                release: { released = $0 }
            )
        )
        // The text provider and the Core AI provider were built before the refused entry.
        XCTAssertEqual(released.count, 2)
    }

    func testTheFactoriesAreReadOnEveryConfigure() throws {
        let bridge = IndeRunCapacitorBridge()
        XCTAssertThrowsError(try bridge.configure(options: ["onnx": ["modelPackage": textPackage]]))

        // Installed after the bridge exists, as an AppDelegate does before JS configures.
        IndeRunCapacitorOnnx.install(text: recorder.text)
        XCTAssertNoThrow(try bridge.configure(options: ["onnx": ["modelPackage": textPackage]]))
        XCTAssertEqual(recorder.texts.count, 1)
    }

    // MARK: - Text

    func testRegistersTheOnnxTextProviderUnderTheUpstreamId() throws {
        installBoth()
        let built = try makeRegistry(["onnx": ["modelPackage": textPackage]])

        XCTAssertTrue(providerIds(built).contains("local.onnx.genai.apple"))
        let provider = try XCTUnwrap(recorder.texts.first)
        XCTAssertNil(provider.options.id)
        XCTAssertEqual(provider.options.modelPackage.id, "phi-mini")
        XCTAssertNil(provider.options.timeout)
        // What the factory built is the bridge's to close.
        XCTAssertEqual(built.owned.count, 1)
    }

    func testRegistersTheOnnxTextProviderUnderAConfiguredIdAndTimeout() throws {
        installBoth()
        let built = try makeRegistry(["onnx": ["modelPackage": textPackage, "id": "text.phi", "timeoutMs": 9_000]])

        let ids = providerIds(built)
        XCTAssertTrue(ids.contains("text.phi"))
        XCTAssertFalse(ids.contains("local.onnx.genai.apple"))
        let provider = try XCTUnwrap(recorder.texts.first)
        XCTAssertEqual(provider.options.id, "text.phi")
        XCTAssertEqual(provider.options.timeout, .milliseconds(9_000))
    }

    func testTheOwnedCloserClosesTheTextProvider() async throws {
        installBoth()
        let built = try makeRegistry(["onnx": ["modelPackage": textPackage]])

        for close in built.owned {
            await close()
        }

        XCTAssertEqual(recorder.texts.first?.closeCount, 1)
    }

    func testTheOnnxTextProviderIsClosedWithTheNeuralRuntimes() throws {
        installBoth()
        let built = try makeRegistry([
            "onnx": ["modelPackage": textPackage],
            "neuralSpeech": [["modelPackage": speechPackage]]
        ])

        XCTAssertEqual(built.owned.count, 2)
    }

    func testARefusedRegistrationAfterTheOnnxProviderReleasesIt() async throws {
        installBoth()
        var released: [@Sendable () async -> Void] = []

        XCTAssertThrowsError(
            try makeRegistry(
                [
                    "onnx": ["modelPackage": textPackage],
                    "neuralSpeech": [["modelPackage": speechPackage, "runtime": "tflite"]]
                ],
                release: { released = $0 }
            )
        )
        XCTAssertEqual(released.count, 1)
        for close in released {
            await close()
        }
        XCTAssertEqual(recorder.texts.first?.closeCount, 1)
    }

    func testAThrowingTextFactoryRejectsTheConfiguration() {
        IndeRunCapacitorOnnx.install(text: { _ in throw FactoryFailure() })

        XCTAssertThrowsError(try makeRegistry(["onnx": ["modelPackage": textPackage]])) { error in
            XCTAssertTrue(error is FactoryFailure)
        }
    }

    func testReconfiguringWithOnnxHandsTheOldTextProviderBackToClose() async throws {
        installBoth()
        let bridge = IndeRunCapacitorBridge()
        _ = try bridge.configure(options: ["onnx": ["modelPackage": textPackage]])

        let replaced = try XCTUnwrap(try bridge.configure(options: ["onnx": ["modelPackage": textPackage]]))
        XCTAssertNotNil(replaced.registry?.get(id: "local.onnx.genai.apple"))
        await replaced.close()
        await replaced.close()

        // Closed once with its configuration; the new one is untouched and still serves.
        XCTAssertEqual(recorder.texts.map(\.closeCount), [1, 0])
        let providers = try await bridge.checkCapabilities()["providers"] as? [[String: Any]] ?? []
        XCTAssertTrue(providers.contains { $0["providerId"] as? String == "local.onnx.genai.apple" })
    }

    // MARK: - Speech

    func testRegistersOneNeuralProviderPerEntryUnderTheUpstreamId() throws {
        installBoth()
        let built = try makeRegistry([
            "neuralSpeech": [
                ["modelPackage": speechPackage],
                ["modelPackage": speechPackage, "id": "speech.neural", "runtime": "onnx", "autoDownload": true]
            ]
        ])

        let ids = providerIds(built)
        XCTAssertTrue(ids.contains("local.onnx.speech.apple:articulino"))
        XCTAssertTrue(ids.contains("speech.neural"))
        XCTAssertEqual(built.registry.get(id: "speech.neural")?.describe().model, "articulino")
        XCTAssertFalse(built.registry.allowsAutoDownload(id: "local.onnx.speech.apple:articulino"))
        XCTAssertTrue(built.registry.allowsAutoDownload(id: "speech.neural"))
        // One runtime per entry, each the bridge's to close.
        XCTAssertEqual(recorder.runtimes.count, 2)
        XCTAssertEqual(built.owned.count, 2)
    }

    func testReleasesTheRuntimesAlreadyBuiltWhenALaterEntryIsRefused() throws {
        installBoth()
        var released: [@Sendable () async -> Void] = []

        XCTAssertThrowsError(
            try makeRegistry(
                [
                    "neuralSpeech": [
                        ["modelPackage": speechPackage],
                        // The same id again: registering it throws after the first runtime exists.
                        ["modelPackage": speechPackage]
                    ]
                ],
                release: { released = $0 }
            )
        )
        // Both runtimes were built; the second was owned before its registration was refused.
        XCTAssertEqual(released.count, 2)
    }

    func testAConfigurationWithNeuralSpeechHandsItsRuntimeBackToClose() async throws {
        installBoth()
        let bridge = IndeRunCapacitorBridge()
        _ = try bridge.configure(options: ["neuralSpeech": [["modelPackage": speechPackage]]])

        let replaced = try XCTUnwrap(try bridge.configure(options: ["systemSpeech": true]))
        let neural = try XCTUnwrap(replaced.registry?.get(id: "local.onnx.speech.apple:articulino"))
        let host = DefaultHostServices.make()
        let beforeClose = await neural.capabilities(host: host)
        XCTAssertNotEqual(beforeClose.reason, "runtime closed")

        await replaced.close()

        // The runtime the app's factory built is closed with the configuration it belonged to.
        let afterClose = await neural.capabilities(host: host)
        XCTAssertEqual(afterClose.reason, "runtime closed")
        let providers = try await bridge.checkCapabilities()["providers"] as? [[String: Any]] ?? []
        XCTAssertTrue(providers.contains { $0["providerId"] as? String == "apple_system_speech" })
        XCTAssertFalse(providers.contains { $0["providerId"] as? String == "local.onnx.speech.apple:articulino" })
    }

    func testAThrowingSpeechFactoryRejectsTheConfiguration() {
        IndeRunCapacitorOnnx.install(speech: { throw FactoryFailure() })

        XCTAssertThrowsError(try makeRegistry(["neuralSpeech": [["modelPackage": speechPackage]]])) { error in
            XCTAssertTrue(error is FactoryFailure)
        }
    }
}
