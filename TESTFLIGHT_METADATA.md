# KVNWEB iOS TestFlight Metadata Template

Use this template before uploading each archive.

## Build Identity
- App name: `KVNWEB`
- Bundle ID: `com.kvnltd.kvnwebios` (or final release value)
- Version (`MARKETING_VERSION`): `<set per release, e.g. 1.0.0>`
- Build (`CURRENT_PROJECT_VERSION`): `<increment each upload>`

## What To Test
- Verify tab navigation: Home, Chat, Workbench, Settings.
- Verify chat send/retry and message persistence after relaunch.
- Verify Workbench load, refresh, add/toggle todo behavior.
- Verify Settings edits persist for user/model/endpoints.

## Contact + Notes
- Contact email: `<release owner email>`
- Demo account: `Not required for local-network MVP` (update if this changes)
- App review notes: `App uses local network to connect to home KVN and AI servers.`

## Compliance
- Encryption/export compliance: `<set in App Store Connect>`
- Local network usage string present in `Info.plist`: `NSLocalNetworkUsageDescription`

## Placeholder Consistency Check
- `CFBundleDisplayName = $(PRODUCT_NAME)`
- `CFBundleName = $(PRODUCT_NAME)`
- `CFBundleShortVersionString = $(MARKETING_VERSION)`
- `CFBundleVersion = $(CURRENT_PROJECT_VERSION)`
- `PRODUCT_NAME = KVNWEB` (or final ship name)

## Endpoint Defaults (Do Not Change In MVP Ship Pass)
- KVN API: `http://192.168.86.79:3001`
- AI API: `http://192.168.86.79:12350`
