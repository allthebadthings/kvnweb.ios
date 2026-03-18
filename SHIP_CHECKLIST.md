# KVNWEB iOS Ship Checklist (TestFlight)

## 1) Xcode Project + Signing
1. Open `KVNWEB-iOS.xcodeproj` in Xcode 16+.
2. Confirm target `KVNWEB-iOS` uses your Apple Developer Team under Signing & Capabilities.
3. Confirm bundle identifier is unique in your account (`com.kvnltd.kvnwebios` or your final value).
4. Ensure deployment target is correct for release (currently iOS 16.0).

## 2) Versioning Before Each Upload
1. Set `MARKETING_VERSION` to the release version (example: `1.0.0`).
2. Increment `CURRENT_PROJECT_VERSION` (build number) for each new upload.
3. Verify Info values resolve correctly at build time:
   - `CFBundleShortVersionString = $(MARKETING_VERSION)`
   - `CFBundleVersion = $(CURRENT_PROJECT_VERSION)`

## 3) Network + Environment Validation
1. Verify backend defaults still work on device Wi-Fi:
   - KVN API: `http://192.168.86.79:3001`
   - AI API: `http://192.168.86.79:12350`
2. In app `Settings`, confirm endpoints and user ID are editable and persist.
3. Validate local network prompt text is appropriate for App Review context.
4. If production backend will not be LAN HTTP, switch to HTTPS endpoint before App Store release.

## 4) MVP UX Smoke Test On Device
1. Chat:
   - Send message once, ensure duplicate taps do not send duplicates.
   - Trigger failure (wrong AI URL) and verify error + Retry behavior.
   - Long-press assistant reply and copy text.
2. Workbench:
   - Initial load shows loading state, then either data or empty/error state.
   - Pull-to-refresh works.
   - Add todo shows optimistic insert; failure rolls back cleanly.
   - Toggle todo shows optimistic update; failure reverts.
3. Project files:
   - Loading/error/retry states render correctly.
   - File content is selectable.

## 5) Release Quality Gates
1. Build and run on:
   - Latest iPhone simulator
   - At least one physical iPhone on local network
2. Archive in Release configuration.
3. Fix all blocking warnings/errors from Archive step.
4. Validate app name displays as `KVNWEB` on device home screen.

## 6) App Store Connect + TestFlight
1. Create app record (if not created) with matching bundle ID.
2. Upload archive via Xcode Organizer.
3. Fill TestFlight metadata:
   - What to test
   - Contact email
   - Demo account notes (if needed)
4. Add internal testers and verify install.
5. Run internal pass and log critical issues before external testing.

## 7) Ship Pass Update (March 2026)
Completed in this pass:
1. Added persistent Local AI chat history across app relaunch using `Codable` + `UserDefaults`.
2. Added structured API error decoding for both AI chat and KVN backend requests and surfaced status/message in existing UI error text.
3. Improved loading/empty/error states in Workbench Projects, Workbench Tracker, and Project file viewer screens.
4. Kept existing endpoint defaults unchanged:
   - KVN API: `http://192.168.86.79:3001`
   - AI API: `http://192.168.86.79:12350`

Remaining:
1. Add lightweight UI test for core tab flows (Chat, Workbench, Settings).
2. Run full archive/TestFlight validation after this pass on physical device and latest simulator.
