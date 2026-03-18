# KVNWEB iOS MVP (SwiftUI)

This is a **separate iPhone app project** for KVNWEB, created under `KVNWEB-iOS/` so the existing web app is untouched.

## What this MVP includes

- SwiftUI iPhone app scaffold
- Core screens mirroring KVNWEB structure:
  - Landing (Home)
  - Chat
  - Workbench (Projects/Todos snapshot)
  - Playground (Menus/Buttons/Backgrounds placeholders)
  - Settings (model + API base URL)
- Local mock data for immediate run/demo
- Shared Xcode scheme included

## Project location

`/home/dev/kvn.ltd/KVNWEB/KVNWEB-iOS`

## Run (Xcode)

1. On macOS with Xcode 16+ installed, open:
   - `KVNWEB-iOS/KVNWEB-iOS.xcodeproj`
2. Select scheme **KVNWEB-iOS**
3. Select an iPhone simulator (e.g., iPhone 16)
4. Press Run (`⌘R`)

## Optional CLI run (macOS)

xcodebuild -project KVNWEB-iOS.xcodeproj -scheme KVNWEB-iOS -destination 'platform=iOS Simulator,name=iPhone 16' build

## UI smoke tests (macOS)

xcodebuild -project KVNWEB-iOS.xcodeproj -scheme KVNWEB-iOS -destination 'platform=iOS Simulator,name=iPhone 16' test

## Release docs

- `SHIP_CHECKLIST.md` for ship-pass status + blockers.
- `TESTFLIGHT_METADATA.md` for upload metadata + naming/version placeholder checks.

## Next integration steps

1. Wire chat to KVNWEB backend `/api/chat` and `/api/chat/history`
2. Add Google auth + token persistence
3. Replace mock project/todo data with `/api/projects`, `/api/todos`, `/api/progress`
4. Add production app icons and launch branding
5. Add tests + CI iOS build job
