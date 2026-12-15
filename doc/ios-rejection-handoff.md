# iOS App Store Rejection — Chat Handoff / Context

> Purpose: Paste this into a new chat to continue without losing context.
> Status at handoff: **Code-side preparation DONE** (privacy manifest, SKAdNetwork, description, build bump). Pending: App Store Connect metadata changes + duplicate app removal.

---

## 1. Project

- **Flutter app name (pubspec):** `emath_app`
- **Root:** `/Users/saurav/Desktop/sandeepdev/flutter/math_kingdom/math_kingdom_builder`
- **Version:** `1.0.1+8` (pubspec); iOS `MARKETING_VERSION = 1.0.0`, `CURRENT_PROJECT_VERSION = 2`
- **iOS Bundle ID:** `com.eflashapps.emath`
- **iOS Team ID:** `MM8CWENXY2`
- **iOS Display Name (Info.plist):** `eMath` (CFBundleDisplayName + CFBundleName)
- **AdMob App ID (Info.plist):** `ca-app-pub-3339897183017333~2660445555`
- **No git repo** at workspace root.
- `flutter analyze`: app code clean; only 1 warning in `third_party/flutter_tts/example/analysis_options.yaml`.

### Important background
This app is a **rebrand of "Math Kingdom"** (`com.forebear.mathkingdombuilder`, Team `NX75C8SF7P`) which is already live on the App Store under another developer account. This is documented in `doc/babyflash-rebrand-plan.md`, which itself predicted both of the current rejections. Apple rejected version **1.0 (2)**, submission ID `dc747435-67ea-4108-82a3-14d1ba97d636`, review date Nov 04 2026, device iPad Air 11-inch (M3).

App Store Connect URL shared by user (NOT accessible by assistant — login required):
`https://appstoreconnect.apple.com/apps/6823596604/distribution/reviewsubmissions/details/dc747435-67ea-4108-82a3-14d1ba97d636`

---

## 2. Rejection message (Apple)

### Guideline 2.3.8 — Performance — Accurate Metadata
> App name and screenshots on the App Store include the term **"kid"**, implying the app is made specifically for children. However, the app was **not submitted as a Kids category app**.
>
> Next steps: remove terms from name/subtitle/icon/screenshots that imply the main audience is children, **OR** if the app is made exclusively for children, select **"Made for Kids"** in the Rating section of App Store Connect.

### Guideline 4.3(a) — Design — Spam
> App shares a similar binary, metadata, and/or concept as apps submitted by other developers, with only minor differences. Submitting similar/repackaged apps is spam.
>
> Next steps: review app concept and submit a unique app with distinct content and functionality.

---

## 3. Root-cause analysis (done)

### 2.3.8
- Mismatch between child-focused store listing (name/screenshots say "kid") and the app not being in the Kids category.
- Two valid fixes: **(A) enroll as Made for Kids**, or **(B) remove all kid/child/baby terms from metadata + screenshots**.

### 4.3(a) — the real, harder problem
- Caused by the app being a rebrand of the still-live "Math Kingdom" (same codebase/UI/concept under a different developer account), and/or similarity to the client's other flash-card apps.
- **Rebranding the name alone will NOT fix this.**
- Reliable fixes:
  - **Option A (recommended):** Remove "Math Kingdom" from sale on the other account, then submit this app.
  - **Option B (keep both live):** Substantial visible differentiation — new icon, brand colors, remove bear mascot / kingdom-castle theme / Fredoka font, new home layout, new sounds, new screenshots, plus 1–2 genuinely unique features not in the original.
- Do NOT repeatedly resubmit the same binary; each resubmission must contain real changes.

---

## 4. Decisions (RESOLVED)

1. **2.3.8 route: Made for Kids** — user chose to fix this first. Set "Made for Kids" = Yes in
   App Store Connect Age Rating; update category to Kids/Education.
2. **4.3(a): old "Math Kingdom" app has ALREADY been removed from sale** on the other developer's
   App Store Connect account. Mention this in the Resolution Center reply.

---

## 5. Code-side changes APPLIED (validation passed)

- `ios/Runner/PrivacyInfo.xcprivacy` — created; declares no tracking, DeviceID/AdvertisingData
  for third-party advertising (non-tracking), and required-reason APIs (UserDefaults CA92.1,
  FileTimestamp C617.1, DiskSpace E174.1, SystemBootTime 35F9.1). Added to Runner target
  Resources build phase in `project.pbxproj`.
- `ios/Runner/Info.plist` — added `SKAdNetworkItems` (Google's official AdMob list, 50 IDs).
- `pubspec.yaml` — description changed from "Baby Flash Cards Math for kids" to
  "eMath - playful number, counting and tracing practice."; version 1.0.1+8 -> 1.0.1+9.
- `ios/Runner.xcodeproj/project.pbxproj` — `CURRENT_PROJECT_VERSION` 2 -> 3 (all 3 Runner configs).
- `plutil -lint` passed for Info.plist, PrivacyInfo.xcprivacy, project.pbxproj.
- `flutter pub get` succeeded.

## 5b. Code-side facts / remaining items

Files and current state:
- `pubspec.yaml` → `description: "Baby Flash Cards Math for kids"` (contains kid/baby terms — should change depending on route).
- `ios/Runner/Info.plist` → display name `eMath` (clean). **Missing `SKAdNetworkItems`** (needed for AdMob).
- `ios/Runner/PrivacyInfo.xcprivacy` → **does not exist** (privacy manifest missing; risk of ITMS-91053 rejection).
- `assets/translations/en.json` → app title `eMath App - by eFlash apps`; some copy uses "children" (reward descriptions lines ~793, ~833). Parent Zone copy uses "child" a lot (lines ~187–417, ~912).
- `assets/translations/hi.json` → uses "बच्चे/बच्चों" (child/children) in Parent Zone copy (lines ~187–913).
- Ads are already child-directed (`AgeRestrictedTreatment.child` in `lib/ads/ad_request_config.dart`) and gated by `lib/ads/parental_ad_gate.dart` + `lib/shared/widgets/parental_gate.dart`.
- Firebase/analytics are commented out in `pubspec.yaml` (good for Kids category).
- No fastlane/metadata folder; store metadata lives only in App Store Connect.
- No screenshots/assets for store listing inside repo.

Planned code changes once route decided:
- If **General audience route:** remove "kid/child/baby/children" from pubspec description, en/hi translations, and any user-visible text; regenerate screenshots without kid wording.
- Add `PrivacyInfo.xcprivacy`.
- Add `SKAdNetworkItems` to Info.plist.
- If **Made for Kids route:** keep child wording; ensure privacy policy mentions AdMob; verify no behavioral ads / third-party tracking.

---

## 6. Separate app review findings (from earlier full review, still valid)

Not related to the rejection but worth fixing later:
1. Parent Zone opens with **no PIN** — `ParentPinService` (`lib/core/services/parent_pin_service.dart`) is implemented but never used. Home → Parent Zone/Settings directly accessible.
2. Progress (stars/completions/streak/performance) is **global, not per child profile** (`RewardProgressService`, `PerformanceService`).
3. Banner ads show in Parent Zone/Settings — `AdService.shouldShowBannerForRoute()` and `isInterstitialBlocked()` exist but are never called; `ScreenBannerHost` shows banner everywhere.
4. Missing asset `assets/animations/confetti.json` referenced by `lib/shared/widgets/celebration_overlay.dart` (overlay appears unused).
5. `KingdomService` stores stale `assets/images/kingdom/...` paths (folder doesn't exist).
6. Dead code: empty `lib/data/repositories/progress_repo.dart` & `profile_repo.dart`; unused `SettingsScreen.showParentControls`; unused `KingdomMapCanvas`; leftover `// ← add` in `ad_service.dart`.
7. Two parallel audio systems (`core/services/audio_service.dart` vs `core/utils/audio_service.dart`) — tech debt.
8. Stale docs: `doc/global-issues.md` and `doc/bug-priority-table.md` list items already fixed.
9. Minimal tests — only splash smoke test in `test/widget_test.dart`.

---

## 7. Recommended next steps

1. Get the 2 pending decisions from user.
2. In App Store Connect (user must do): fix Name/Subtitle/screenshots per route; set/clear "Made for Kids"; remove old app from sale or plan differentiation.
3. In code (assistant can do): update pubspec description, translations, add `PrivacyInfo.xcprivacy`, add `SKAdNetworkItems`, bump build number.
4. Rebuild, TestFlight test, resubmit with real changes + a reply in Resolution Center explaining what changed.
