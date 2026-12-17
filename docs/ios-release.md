# iOS release guide

How to build Hoowlib for the App Store / TestFlight and what to do when code signing fails.

> Never commit certificates, private keys, provisioning profiles, `.p12` files, app-specific passwords or your Team ID / certificate hashes. Use the placeholders below and keep real values local.

## 1. Prepare the release

1. Bump `version` in `pubspec.yaml` (`x.y.z+build`). The build number must be higher than the last upload to App Store Connect.
2. Add an entry to `CHANGELOG.md`.
3. Make sure the working tree is clean and `flutter analyze` passes.

`dart run buildit.dart` can bump the version interactively, but it only runs `flutter build ios --release` (no `.ipa`).

## 2. Build the archive and IPA

```zsh
flutter build ipa --release
```

Output:

- Archive: `build/ios/archive/Runner.xcarchive`
- IPA (if signing succeeds): `build/ios/ipa/`

Check the version afterwards:

```zsh
unzip -p build/ios/ipa/*.ipa 'Payload/Runner.app/Info.plist' > /tmp/Info.plist
plutil -extract CFBundleShortVersionString raw /tmp/Info.plist
plutil -extract CFBundleVersion raw /tmp/Info.plist
```

## 3. Upload

- **Transporter** (Mac App Store): drag the `.ipa` in and click *Deliver*.
- **Xcode Organizer**: `open build/ios/archive/Runner.xcarchive` → *Distribute App* → *App Store Connect* → *Upload*.
- **CLI**: `xcrun altool --upload-app -f <file>.ipa -t ios -u <apple-id> -p <app-specific-password>`

Then select the build in App Store Connect / TestFlight.

## 4. Troubleshooting code signing

Useful check: list the signing identities on this Mac.

```zsh
security find-identity -v -p codesigning
```

A healthy setup has a valid *Apple Development* and a valid *Apple/iPhone Distribution* identity, both with a private key in the login keychain. Entries marked `CSSMERR_TP_CERT_REVOKED` are unusable.

### "Signing certificate is invalid" during archive

The Development certificate is revoked, expired or its private key is missing on this Mac.

- Xcode → Settings → Accounts → *Manage Certificates* → **+** → *Apple Development* creates a new one with a key on this Mac.
- Check *Signing & Capabilities* in `ios/Runner.xcworkspace`: team set, *Automatically manage signing* on.

### "Signing certificate is invalid" during export (archive works)

Automatic export can pick a cloud-managed Distribution certificate that is not usable locally. Export the existing archive with manual signing instead:

1. In the Apple Developer portal (*Certificates, Identifiers & Profiles → Profiles*) create a profile of type **App Store Connect** for `de.deckelmouck.fluhoowlib`, using your valid Distribution certificate. Download it.
2. Install it by double-clicking, or copy it to `~/Library/Developer/Xcode/UserData/Provisioning Profiles/<UUID>.mobileprovision`. Inspect it with:
   ```zsh
   security cms -D -i <profile>.mobileprovision
   ```
   Check `Name`, `UUID`, `get-task-allow` (must be `false`) and that the certificate matches your Distribution identity.
3. Create `ExportOptions.plist` (keep it outside the repo):
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0"><dict>
     <key>method</key><string>app-store-connect</string>
     <key>teamID</key><string>TEAM_ID</string>
     <key>signingStyle</key><string>manual</string>
     <key>signingCertificate</key><string>DISTRIBUTION_CERT_SHA1</string>
     <key>provisioningProfiles</key><dict>
       <key>de.deckelmouck.fluhoowlib</key><string>PROFILE_NAME</string>
     </dict>
     <key>uploadSymbols</key><true/>
   </dict></plist>
   ```
4. Export:
   ```zsh
   xcodebuild -exportArchive \
     -archivePath build/ios/archive/Runner.xcarchive \
     -exportOptionsPlist /path/to/ExportOptions.plist \
     -exportPath build/ios/ipa
   ```

Notes:

- Profiles named "iOS Team Store Provisioning Profile ..." are Xcode-managed and cannot be used with manual signing. Create your own profile in the portal.
- Export logs are in the `*.xcdistributionlogs` folder printed by `xcodebuild`. They contain account details, so do not paste them publicly.

## 5. After the build

- `git status`: newer Xcode/Flutter versions may modify `ios/Runner.xcodeproj/project.pbxproj`, the `Runner.xcscheme` or `ios/Runner/Info.plist`. Only commit those on purpose.
- Update the version badges in `README.md` once the build is released.
