## [1.5.0](https://github.com/independo-gmbh/capacitor-inderun/compare/v1.4.0...v1.5.0) (2026-12-16)

### ⚠ BREAKING CHANGES

* **bridge:** A request with any field outside the 1.1 schema, an inline
secret, or a non-object payload is now refused with an Internal validation
error (details.validationIssues) before it reaches native code. The iOS and
Android bridges previously dropped unknown fields silently. stream() reports a
validation refusal as a rejected promise. Web validation errors carry no
runId.
* **deps:** the bridge speaks IndeRun contract 1.1 only and
requires IndeRun 0.7 on every platform. Requests with schemaVersion
"1.0" are refused; send "1.1".

### Features 🚀

* **bridge:** validate raw task requests before native code and carry speech controls ([f1c1ea8](https://github.com/independo-gmbh/capacitor-inderun/commit/f1c1ea8400007be8b94dbf8d316a451469c2b371)), closes [independo-gmbh/inderun#250](https://github.com/independo-gmbh/inderun/issues/250)
* **deps:** track inderun 0.7.0 and contract 1.1 ([27d52bd](https://github.com/independo-gmbh/capacitor-inderun/commit/27d52bda4377f08e4b51a5befbca2a96327fc25f))

### Documentation 📚

* speech controls example and example-app smoke buttons ([67f2446](https://github.com/independo-gmbh/capacitor-inderun/commit/67f24468e759cbc498efb4c343e0ca1ad495107a))

## [1.4.0](https://github.com/independo-gmbh/capacitor-inderun/compare/v1.3.0...v1.4.0) (2026-12-15)

### ⚠ BREAKING CHANGES

* **deps:** iOS no longer links ONNX Runtime by default; apps that configure onnx or neural speech with runtime "onnx" on iOS must add inderun-onnx-swift and install the IndeRunCapacitorOnnx factories.

### Features 🚀

* **ios:** opt-in ONNX factories for apps that link inderun-onnx-swift ([1bcb4eb](https://github.com/independo-gmbh/capacitor-inderun/commit/1bcb4eb85614998dc4a256bfc74310a318cb125f))

### Bug Fixes 🛠️

* **deps:** pin inderun 0.6.0 and drop IndeRunOnnxProviders from the iOS package ([4a01b16](https://github.com/independo-gmbh/capacitor-inderun/commit/4a01b16697ece997f849a12810703a84241e6033)), closes [independo-gmbh/inderun#313](https://github.com/independo-gmbh/inderun/issues/313)

### Documentation 📚

* ONNX on iOS opt-in and 1.4 migration ([1bcf517](https://github.com/independo-gmbh/capacitor-inderun/commit/1bcf5177b6d2849e18e45ff1db8a77cffa9a6eb2))
* open the README with the IndeRun icon header and the launch tagline ([408b292](https://github.com/independo-gmbh/capacitor-inderun/commit/408b292bb8aa118ed1b46ba83902c985aa4d4d2a))

### Miscellaneous Chores 🛠️

* **github:** add a device report issue template ([7d3dd3e](https://github.com/independo-gmbh/capacitor-inderun/commit/7d3dd3e03c7876172379f308b368f201474db935))

## [1.3.0](https://github.com/independo-gmbh/capacitor-inderun/compare/v1.2.0...v1.3.0) (2026-11-11)

### ⚠ BREAKING CHANGES

* the re-exported contract types now come from inderun 0.5.0-rc.20.
`ProviderDescriptor` and `ProviderDynamicCapabilities` gain optional `taskCapabilities`
(new exported types `ProviderTaskCapability`, `ProviderTaskAvailability`, `ProviderVoice`,
`ProviderReadiness`, `ProviderPrivacy`). Consumers also depending on inderun directly must
move to 0.5.0-rc.20 on every platform.
The capability types (`ProviderCapabilitySnapshot`, `ProviderDescriptor`,
`ProviderDynamicCapabilities`, and the types around them) are now aliases of the generated
contract types: stricter shapes, and no declaration merging.
`configure()` now keeps one native engine and closes the previous one: its in-flight streams
and prepares end cancelled, its artifacts are released, and `configure()` waits for in-flight
runs before it resolves.
`onnx` is now registered on iOS and Android, not only on the web.
The plugin now depends on ONNX Runtime, the neural speech modules and Core AI (iOS) or
onnxruntime-android and DJL (Android), which increases app size even for apps that never use them.
The low-level plugin contract gains `startPrepare`, `readArtifact`, `disposeArtifact` and `close`,
so code that implements `IndeRunCapacitorPluginContract` itself must add them.

### Features 🚀

* keep one native engine per configuration and bridge prepare and artifacts ([1a8f434](https://github.com/independo-gmbh/capacitor-inderun/commit/1a8f434c4eb0790712010b086646d1c1051d447d))
* run neural voices on Core AI on iOS 27 ([480c02f](https://github.com/independo-gmbh/capacitor-inderun/commit/480c02ff01f49f5c9d6ec3d4785fe021e371621e))
* run ONNX text models on iOS and Android ([76e1162](https://github.com/independo-gmbh/capacitor-inderun/commit/76e1162a9f98ac02eafc5dffac369860067d1c47))
* speak, generate and list voices through the bridge ([7b23020](https://github.com/independo-gmbh/capacitor-inderun/commit/7b230203a57f328285dab1efabf6264eb177ceb4))
* track inderun 0.5.0-rc.20 ([6f56c1d](https://github.com/independo-gmbh/capacitor-inderun/commit/6f56c1dbfb181fe32e42fc297e3c5c6193d92743))

### Bug Fixes 🛠️

* **deps:** patch undici, fast-uri and vite advisories ([7560dde](https://github.com/independo-gmbh/capacitor-inderun/commit/7560dde2476d8580b99e0320e1a197333c1dea19))
* **deps:** track inderun 0.5.0 ([7726bb9](https://github.com/independo-gmbh/capacitor-inderun/commit/7726bb9eff8200e84045c87fa6e92960c5096300))
* **deps:** track inderun 0.5.0-rc.21 ([5e55188](https://github.com/independo-gmbh/capacitor-inderun/commit/5e55188906b8b3f76e3374aed7d7e23477273553))
* harden engine replacement and artifact decoding ([e40c286](https://github.com/independo-gmbh/capacitor-inderun/commit/e40c286b705c7c90e75d789a15215910e42b393b))
* keep generated snippet config out of git and derive the SwiftPM constraint from versions.json ([6c49195](https://github.com/independo-gmbh/capacitor-inderun/commit/6c4919520f5f9dcda294ababeff987d02b5dfc5f))
* keep iOS configure ordered with the plugin call queue ([41f972b](https://github.com/independo-gmbh/capacitor-inderun/commit/41f972b572467eaf107cf1fe8ff00994f61ae3de))
* match the SwiftPM operator exactly in the version drift check ([b55af4e](https://github.com/independo-gmbh/capacitor-inderun/commit/b55af4ee9828a4574f4fc4cb9908250cc9b78f47))
* release ONNX text models and Core AI providers on reconfigure ([56b47a8](https://github.com/independo-gmbh/capacitor-inderun/commit/56b47a818c61f7be4680fedce40effaa1c57133f))

### Documentation 📚

* add a local-first starter app ([28eed2d](https://github.com/independo-gmbh/capacitor-inderun/commit/28eed2dfaeb031687dabd952cd61a0d827e10329))
* describe native ONNX registration in the API reference ([9711c6c](https://github.com/independo-gmbh/capacitor-inderun/commit/9711c6cbe00d37f11544096a3fe3c4cec8bbc7b2))
* document the public API with TSDoc ([9f4dfe2](https://github.com/independo-gmbh/capacitor-inderun/commit/9f4dfe2fceb4a2ff6bbe17a5017d82a1d9c4a6ab))
* lead the README with local-first execution ([64a2444](https://github.com/independo-gmbh/capacitor-inderun/commit/64a24449be0d705ea9e4b3df4592b789f397ccf4))
* retitle the bridge test app and add a speech panel ([609c028](https://github.com/independo-gmbh/capacitor-inderun/commit/609c02832925c50e45b5848c712b614ea9cc8c61))

### Miscellaneous Chores 🛠️

* **deps-dev:** bump the npm-routine group with 2 updates ([7fddccd](https://github.com/independo-gmbh/capacitor-inderun/commit/7fddccd38a06634c3f42a0345d98cbe04dc05ff2))
* **deps:** bump org.jetbrains.kotlin:kotlin-gradle-plugin ([6eac2c7](https://github.com/independo-gmbh/capacitor-inderun/commit/6eac2c7cd6dd43d6b2ff9a9c4ff8919871bcd297))
* **deps:** bump the gradle-routine group across 1 directory with 2 updates ([a5e9428](https://github.com/independo-gmbh/capacitor-inderun/commit/a5e942815ae6c6827a3a916795c0ac8811660d3c))
* type-check README snippets with ADR 024 markers ([e5d973d](https://github.com/independo-gmbh/capacitor-inderun/commit/e5d973d920bbc4644af042e6daf480458c9cc44f))

### CI/CD 👷

* compile the iOS plugin sources for the simulator ([3c1c85e](https://github.com/independo-gmbh/capacitor-inderun/commit/3c1c85ecffd26e430f56b184010cbc0bdecba9b8))

## [1.2.0](https://github.com/independo-gmbh/capacitor-inderun/compare/v1.1.1...v1.2.0) (2026-10-21)

### ⚠ BREAKING CHANGES

* the openAI bootstrap option takes models: string[] instead of model: string, and OpenAI targets are registered as "openai:<model>" (for example "openai:gpt-5.2") on every platform instead of "openai". Code that compares provider ids must expect the new ids.

### Features 🚀

* forward model profiles and execution provenance ([92c8433](https://github.com/independo-gmbh/capacitor-inderun/commit/92c84333c1b570d619d5203b9ac90f345c0c26b7))
* track inderun 0.4.0 with model-bound OpenAI targets ([ca073e4](https://github.com/independo-gmbh/capacitor-inderun/commit/ca073e45dcab8ac804f02621029458521bb796e5))

### Miscellaneous Chores 🛠️

* **release:** release breaking changes as minor while inderun is pre-1.0 ([adbea0c](https://github.com/independo-gmbh/capacitor-inderun/commit/adbea0cfd46b4002aa529e19edc9beffa3422cda))

## [1.1.1](https://github.com/independo-gmbh/capacitor-inderun/compare/v1.1.0...v1.1.1) (2026-10-20)

### Bug Fixes 🛠️

* **deps:** patch handlebars, postcss, nanoid and source-map-js advisories ([19f290e](https://github.com/independo-gmbh/capacitor-inderun/commit/19f290ee8a8001104c7cf152ddf283403dcae819))
* **deps:** track inderun 0.3.3 on all three platforms ([39e93a3](https://github.com/independo-gmbh/capacitor-inderun/commit/39e93a3226a7d052803a8fb694ee009fc0eaef48))

### Miscellaneous Chores 🛠️

* **deps:** bump gradle-wrapper in /android in the gradle-routine group ([e378f6a](https://github.com/independo-gmbh/capacitor-inderun/commit/e378f6a8a51b5600b422ab216657724928912e5b))
* **deps:** bump the npm-routine group with 3 updates ([2ef2dcc](https://github.com/independo-gmbh/capacitor-inderun/commit/2ef2dccfcfe35c42c443189c443fa94c5ef823b6))

## [1.1.0](https://github.com/independo-gmbh/capacitor-inderun/compare/v1.0.0...v1.1.0) (2026-10-04)

### Features 🚀

* bridge checkCapabilities() for provider availability ([3c44262](https://github.com/independo-gmbh/capacitor-inderun/commit/3c44262382ad36b109894e856a747f014546e57c))
* bridge IndeRun Mode 2 streaming (closes [#149](https://github.com/independo-gmbh/capacitor-inderun/issues/149)) ([#23](https://github.com/independo-gmbh/capacitor-inderun/issues/23)) ([d4fa341](https://github.com/independo-gmbh/capacitor-inderun/commit/d4fa3414bdfa49e150f321609f3deb60a21ba3ad))
* **web:** register the web on-device providers from configure() ([40c30ee](https://github.com/independo-gmbh/capacitor-inderun/commit/40c30ee5db97d37d72cee841f6c3fb56d4d71074))

### Bug Fixes 🛠️

* **deps:** track inderun 0.3.2 on all three platforms ([1e54a0b](https://github.com/independo-gmbh/capacitor-inderun/commit/1e54a0b4413578921fd6d8532afdc193f7ae78f9))
* **deps:** track the stable inderun 0.3.0 release on all three platforms ([82cde1c](https://github.com/independo-gmbh/capacitor-inderun/commit/82cde1c7ef476d273e7dec87bf35a45c7b2fd7c6))
* **example-app:** hide elements whose display is set by a class ([e191124](https://github.com/independo-gmbh/capacitor-inderun/commit/e191124366e9dc321a06dd78a8360dc1ebb0be5b))
* **ios:** coerce encoded payloads to JSObject instead of casting ([d7e56d4](https://github.com/independo-gmbh/capacitor-inderun/commit/d7e56d4f3b3ea3a6df574f32bde93c97bba7384f)), closes [#if](https://github.com/independo-gmbh/capacitor-inderun/issues/if)
* **ios:** declare the iOS 16 floor the IndeRun dependency requires ([05ec452](https://github.com/independo-gmbh/capacitor-inderun/commit/05ec4528151c388ee0bde183d26d33e01b3f41e6))
* **ios:** decode the OpenAI endpoint from the endpointUrl wire key ([#22](https://github.com/independo-gmbh/capacitor-inderun/issues/22)) ([6073c37](https://github.com/independo-gmbh/capacitor-inderun/commit/6073c37daa6e206f3593996e44806ddaf21107a5))
* make the plugin consumable by a Capacitor app on both platforms ([78c58b4](https://github.com/independo-gmbh/capacitor-inderun/commit/78c58b42a50144bd241cbdda9a9b41f87592ac4b)), closes [#if](https://github.com/independo-gmbh/capacitor-inderun/issues/if)
* **release:** only treat an upper-case, colon-terminated footer as a breaking change ([4be1fe3](https://github.com/independo-gmbh/capacitor-inderun/commit/4be1fe3eab499df9a494f686401c5e1c5835b90e))

### Documentation 📚

* **example-app:** showcase streaming, provider routing and failure surfaces ([c328675](https://github.com/independo-gmbh/capacitor-inderun/commit/c32867579adc81a7ee1937768db4ba0aa4b92227))
* lead with on-device execution and cloud fallback ([c6307b7](https://github.com/independo-gmbh/capacitor-inderun/commit/c6307b71c446e08b73d0a545c71d118ad25f39f3))
* **readme:** state the supported inderun version and retire the prerelease rule ([b9e0183](https://github.com/independo-gmbh/capacitor-inderun/commit/b9e01835fae63f65a7f3aaecfc15da1bc4be3ee1))

### Miscellaneous Chores 🛠️

* **deps-dev:** bump @semantic-release/changelog from 6.0.3 to 7.0.0 ([c892b5f](https://github.com/independo-gmbh/capacitor-inderun/commit/c892b5feccaf2751a140c026d8a31bb3bab4d4a6))
* **deps-dev:** bump @semantic-release/git from 10.0.1 to 11.0.1 ([14d1e71](https://github.com/independo-gmbh/capacitor-inderun/commit/14d1e71f17e2c6ce557f5491ae5875828fe082e8))
* **deps-dev:** bump @types/node ([cd55a96](https://github.com/independo-gmbh/capacitor-inderun/commit/cd55a9661d8c427fe9489bb70c6c006f7d5e6f4d))
* **deps-dev:** bump vitest from 4.1.11 to 5.0.2 ([0ac08ac](https://github.com/independo-gmbh/capacitor-inderun/commit/0ac08ac49f60d15d9530e7e52613c2be1ec7d88b))
* **deps:** bump actions/setup-java ([191bb4f](https://github.com/independo-gmbh/capacitor-inderun/commit/191bb4f9e19f6c52ac3b95762542e0f4384d2189))
* **deps:** bump org.json:json from 20260522 to 20260814 in /android ([85e8136](https://github.com/independo-gmbh/capacitor-inderun/commit/85e81363a1501be73293fc9f137767fde1f36a2a))
* **deps:** bump the gradle-routine group in /android with 6 updates ([c779b44](https://github.com/independo-gmbh/capacitor-inderun/commit/c779b440ac299117db3590783a66f1c696b88a60))
* **deps:** bump the npm-routine group across 1 directory with 2 updates ([a1858cb](https://github.com/independo-gmbh/capacitor-inderun/commit/a1858cb50908025c9965565797c5c365ac04c05e))
* **deps:** bump vitest to ^4.1.11 ([5ecf9d1](https://github.com/independo-gmbh/capacitor-inderun/commit/5ecf9d1366fe6f771a81197a74fd72d6df44feeb)), closes [6-#8](https://github.com/independo-gmbh/6-/issues/8) [#9](https://github.com/independo-gmbh/capacitor-inderun/issues/9)
* **deps:** refresh fast-uri, undici and js-yaml to patched versions ([6b4125a](https://github.com/independo-gmbh/capacitor-inderun/commit/6b4125a4c7cd69d76e8642553204ac243c80c51e)), closes [2-#5](https://github.com/independo-gmbh/2-/issues/5) [#12](https://github.com/independo-gmbh/capacitor-inderun/issues/12) [#9](https://github.com/independo-gmbh/capacitor-inderun/issues/9)
* **deps:** stop Dependabot bumping inderun, @types/node majors and Capacitor core ([561ae29](https://github.com/independo-gmbh/capacitor-inderun/commit/561ae29ec7ded6014805a83f60f3bc792a270459)), closes [#27](https://github.com/independo-gmbh/capacitor-inderun/issues/27)

### Code Refactors 🏗️

* **web:** type the createIndeRunWeb options from the SDK's own interface ([13796ac](https://github.com/independo-gmbh/capacitor-inderun/commit/13796ac60bc8be61b38365ced014b5d991418841))

### Tests 🛠️

* cover nested route-plan diagnostics across the JSON bridge ([4b6df0d](https://github.com/independo-gmbh/capacitor-inderun/commit/4b6df0da8c309e8aa85ea9ec4b6ddbd6bd341618))

## 1.0.0 (2026-08-17)

### Features 🚀

* seed standalone Capacitor bridge from the IndeRun monorepo ([91f8a5a](https://github.com/independo-gmbh/capacitor-inderun/commit/91f8a5a6499f79d1d3f32a0a9428a64130097aaf)), closes [#73](https://github.com/independo-gmbh/capacitor-inderun/issues/73)

### Bug Fixes 🛠️

* rename release.config.js to .cjs for ESM compatibility ([f073278](https://github.com/independo-gmbh/capacitor-inderun/commit/f073278852535f70c61c5260963ef620a159d82b)), closes [#14](https://github.com/independo-gmbh/capacitor-inderun/issues/14)

### Miscellaneous Chores 🛠️

* **deps-dev:** bump typescript from 6.0.3 to 7.0.2 ([f1e4243](https://github.com/independo-gmbh/capacitor-inderun/commit/f1e424316f38dac5a6c94da7c6d46f627a264e75))
* **deps:** bump actions/setup-node in the actions-routine group ([53d53e6](https://github.com/independo-gmbh/capacitor-inderun/commit/53d53e6a46e30d2ab0d67b0bf975b554e17d7b23))
* initialize repository ([987da36](https://github.com/independo-gmbh/capacitor-inderun/commit/987da36d27a2b4c6b588b3dc29cd6bcea7763f25))
* prep repo for first publish on inderun 0.2.2 ([4ed3309](https://github.com/independo-gmbh/capacitor-inderun/commit/4ed3309f916e0f703bd80bfde71a61baf6bf6b00))
