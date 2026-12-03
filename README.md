<img align="center" src="./logo.svg" height="256" width="256" alt="Agena Logo"></img>

[![Build, Test and Auto-Release](https://github.com/lucasew/agena/actions/workflows/autorelease.yml/badge.svg)](https://github.com/lucasew/agena/actions/workflows/autorelease.yml)

<a href="https://hosted.weblate.org/engage/agena/">
<img src="https://hosted.weblate.org/widget/agena/multi-auto.svg" alt="Status da tradução" />
</a>

[Download](https://github.com/lucasew/agena) (Android 6.0+)

* Gemini browser implementation made in Java for Android that can render gemtext as native components.
* If the browser can't handle a data type it downloads and opens the file.
* Works in degoogled phones. The initial tests were in a Galaxy S4 with LineageOS without gapps.
* TLS support with [conscrypt](https://github.com/google/conscrypt).
* Works with Android 6.0 (API 23) or newer.
* It uses the Android's activity stack to implement previous page.
* Works fine and fast even on a 512MB Galaxy Pocket Neo and a very slow whitelabel tablet.
* Allows seeing the full stacktrace if it finds an unhandled error.
* Comprehensive test suite with automated CI/CD testing.

# Release signing

`applicationId` is `br.tec.lew.agena` on Play, F-Droid and GitHub. The upload
keystore is never stored in this repository. Release builds are signed only
when every variable below is set. The key alias and the passwords come only
from the environment.

* `AGENA_KEYSTORE_FILE`: path to the PKCS#12 (`.p12`) upload keystore
* `AGENA_KEYSTORE_PASSWORD`: keystore password
* `AGENA_KEY_ALIAS`: key alias inside that keystore
* `AGENA_KEY_PASSWORD`: key password (on a PKCS#12 file this is often the same value as the keystore password; it still has to be set)

`mise run build:release` builds the release APK (`assembleRelease`).
`mise run build:bundle` builds the release AAB (`bundleRelease`).
Those tasks also accept `AGENA_KEYSTORE_BASE64` (base64 of the same `.p12`)
when `AGENA_KEYSTORE_FILE` is unset. `AGENA_KEYSTORE_FILE` wins when both are
set. Plain `./gradlew assembleRelease` reads `AGENA_KEYSTORE_FILE` only.

If none of the variables are set, the release build is unsigned and succeeds.
That is what F-Droid does, and what a local build without secrets does. If
some are set and some are missing, the build stops and names the missing
variables.

GitHub Actions passes the secrets `AGENA_KEYSTORE_BASE64`,
`AGENA_KEYSTORE_PASSWORD`, `AGENA_KEY_ALIAS` and `AGENA_KEY_PASSWORD` into
those tasks. Without the secrets, the workflow still uploads the unsigned
release APK and AAB.

Store listing text and graphics are in `fastlane/metadata/android/`.

# Features

* Images
* Big texts
* Hyperlinks rendered as buttons with deeplink support
* Gemlog access
* Headings
* Lists

# Protocol Compliance

✅ **Fully compliant with the Gemini Protocol Specification**

* ✅ All status codes (10-69) implemented
* ✅ Input prompts (10-11) with dialog support
* ✅ Redirect limit (max 5)
* ✅ URI validation (1024 byte limit)
* ✅ TLS 1.2+ with SNI support
* ✅ Certificate error handling (60-69)
* ✅ Comprehensive error messages

# TODO

* [ ] Full TOFU certificate persistence
* [ ] Client certificate generation and management

# Screenshots

![Main view](./demo/1.png)
![Historic page](./demo/2.png)
![Browser view](./demo/3.png)
