# Dalje for iPhone

SwiftUI, iOS 16 or later. Two counts and two durations are stored on the device.

## First build

1. Extract the ZIP and add its contents to a private GitHub repository. Keep codemagic.yaml alongside Dalje.xcodeproj at the repository root. Include the shared scheme and asset catalog.
2. Sign in to Codemagic, grant access to that repository, and add it as a native iOS app using codemagic.yaml.
3. Start **Dalje iOS compile check** manually. This runs an unsigned Release build. If Codemagic requires the named Apple integration during configuration validation, complete the integration step below first.

## One-time Apple setup

1. Use an active Apple Developer Program membership. In Certificates, Identifiers & Profiles register an explicit App ID with bundle ID `app.dalje.counters.a71f39`. This proposed ID has not been reserved. If you choose another ID, replace it in both Dalje.xcodeproj/project.pbxproj and codemagic.yaml before the first upload.
2. In App Store Connect create a new iOS app with that identifier. Choose an available app name, primary language and unique SKU, for example Dalje-iOS-001.
3. In Users and Access → Integrations, create a team App Store Connect API key with App Manager access. Store the .p8 file securely. In Codemagic team settings, add an App Store Connect integration named exactly **Dalje** using the issuer ID, key ID and private key. Never commit credentials.
4. In Codemagic team settings under iOS code signing identities, generate an Apple Distribution certificate using that integration or upload a matching distribution certificate with its private key. Create an App Store Connect distribution provisioning profile for the explicit App ID and that certificate in Apple Developer. Fetch or upload the profile in Codemagic. The workflow selects the stored signing files automatically.

## Internal TestFlight builds

Run **Dalje TestFlight** manually on a trusted commit. Each build uses the Codemagic project build number. If migrating an existing listing, ensure it exceeds previously uploaded numbers. Version 1.0 is in the Xcode project.

Publishing uploads the signed IPA to App Store Connect. The two false flags skip external beta review and public App Store submission. After processing, open TestFlight in App Store Connect, create an internal group, add your eligible Apple account and assign the build. Install Apple's TestFlight app on your iPhone and accept the invitation.

The current app uses local preferences and no non-exempt encryption. Reassess the privacy manifest and encryption declaration if adding analytics, networking or other SDKs.
