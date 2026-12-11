# Ventus Open-Meteo

The [Open-Meteo](https://open-meteo.com) forecast provider for [Ventus](https://github.com/forescoop/ventus): forecasts from several weather models, marine data and place search, translated into the [Ventus core](https://github.com/forescoop/ventus-core) forecast format.

## Use

```swift
.package(url: "https://github.com/forescoop/ventus-openmeteo.git", from: "0.1.0")
```

Product: `VentusOpenMeteo`. Register it at launch:

```swift
import Ventus
import VentusOpenMeteo

ForecastProviderRegistry.register(OpenMeteoForecastService.option)
```

To work on it together with a local checkout of the core, add that checkout to your Xcode workspace (or run `swift package edit ventus-core --path ../ventus-core`); it replaces the published version.

## Test

```sh
swift test
```

Tests use recorded responses and never reach the network. `testCityTableMatchesTheWebsite` runs only when the Ventus website is checked out next to this package.

## Android

`android/` holds `:openmeteo` (coordinates `org.forescoop.ventus:openmeteo`): `OpenMeteoForecastProvider` with its client, model catalog and translator, implementing the Kotlin core's `ForecastProvider`. Built alone, its `settings.gradle.kts` fetches [ventus-core](https://github.com/forescoop/ventus-core) at the ref in `android/dependencies.properties` into `android/.deps/` and includes it as source. Inside the Ventus Android app, the app's own core is used instead.

```sh
cd android && ./gradlew testDebugUnitTest
```

To build against a local core checkout, add `ventus-core.dir=../../ventus-core` to `android/local.properties`.

## Data

Weather data by [Open-Meteo.com](https://open-meteo.com), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); apps that show it must credit Open-Meteo.com. Use of the free API is subject to Open-Meteo's terms.

## License

The code is MIT — see [LICENSE](LICENSE).
