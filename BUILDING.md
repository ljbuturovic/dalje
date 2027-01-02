# Building Dalje

## Run it locally

On a Mac with Xcode and an iOS Simulator runtime installed, run

```sh
git clone https://github.com/ljbuturovic/dalje.git
cd dalje
open Dalje.xcodeproj
```

Choose the **Dalje** scheme and an iPhone simulator, then press **⌘R**. The deployment target is iOS 16. There are no external Swift packages to install. The simulator is enough to explore the interface. Use a physical iPhone to test haptics.

To install your own build on a device, choose your signing team and a unique bundle identifier under **Signing & Capabilities** in Xcode.

## Where things live

- [Dalje.swift](Dalje.swift) contains the dashboard, editing, local storage, press-and-hold behavior and About screen.
- [Assets.xcassets](Assets.xcassets) contains the app icon.
- [docs](docs) is the public GitHub Pages site. Changes there update the support and privacy pages.
- [codemagic.yaml](codemagic.yaml) defines the build workflows. [ci/archive.py](ci/archive.py) matches the installed provisioning profile to a signing identity, then archives and exports the app.

## Quick checks before releasing

1. Rename a counter and set it to 75. Switch to time and back. Expect 01:15, then 75, with the same custom name.
2. Tap + and − once each. Hold either button to repeat, then release or slide away. Check that the value stops changing and the other counters stay put.
3. Reopen the app and check that names, values and modes were saved. Check light and dark appearance and both links under About.

## Codemagic and TestFlight

The original repository uses a push webhook. **Dalje TestFlight** runs on pushes to `main`, uses the Codemagic project build number and uploads the signed IPA to App Store Connect. Public App Store submission is separate. **Dalje iOS compile check** is a manual unsigned Release build.

### Setting up distribution for a fork

1. Connect the fork to Codemagic as a native iOS app using the root `codemagic.yaml`. For automatic builds, configure the push webhook in the app’s Webhooks settings.
2. Register your own explicit App ID and create a corresponding App Store Connect record. Replace `app.dalje.counters.a71f39` in `Dalje.xcodeproj/project.pbxproj`, `codemagic.yaml` and `ci/archive.py`. Update the in-app support and privacy links for your release.
3. Configure an App Store Connect API key in Codemagic’s Developer Portal integration. Name the integration `Dalje` or change the reference in `codemagic.yaml`.
4. Generate or import an Apple Distribution certificate with its private key in Codemagic. Create an App Store Connect provisioning profile for your App ID and that certificate, then import it in Codemagic. Keep all credentials out of Git.
5. Run the TestFlight workflow and check the uploaded build in App Store Connect. Assign it to an internal testing group after processing.
