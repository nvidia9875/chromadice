# iOS release checklist — Chromadice

Account type: **Individual** ($99/yr). Apple ID: `jellyfishpink.icecream@gmail.com`.
Bundle ID: `com.jellyfishpink.chromadice` (permanent).

> **STATUS (2026-07-02): ENROLLMENT ACTIVE — build + assets ready.** Membership
> confirmed Active, Team ID `2RVJCYQQT9` (matches Xcode). A signed App Store IPA,
> the launch/splash screen, all screenshots, and the support/privacy pages are
> generated (see below). What's left is the App Store Connect **web** steps +
> uploading the IPA. Full resume steps also in agent memory `ios-publishing-resume`.
>
> **Ready-to-use artifacts:**
> - IPA (App Store signed): `app/build/ios/ipa/chromadice.ipa` (v1.0.0, build 1)
> - Screenshots: `docs/store/screenshots/{iphone,ipad}/` — 4 each (menu, game,
>   game-over/new-best, how-to-play). iPhone 1320×2868, iPad 2064×2752.
> - Support + Privacy pages: `docs/store/site/{index.html,privacy.html}` (host these)
> - Launch/splash: branded, theme-adaptive (`flutter_native_splash`, source mark
>   `app/assets/icon/splash_logo.png`).
>
> **Note (signing):** a later re-`flutter build ipa` failed with "No Accounts /
> no iOS Distribution certificate" — a transient Xcode account state. The existing
> `chromadice.ipa` above is already distribution-signed and uploadable as-is. To
> rebuild, open Xcode → Settings → Accounts, confirm the Apple ID, then retry.

## 1. Apple Developer account — YOU
- [x] New Apple ID `jellyfishpink.icecream@gmail.com` with 2FA; old account removed from Xcode.
- [x] Enrolled in **Apple Developer Program** (Individual, $99/yr).
- [x] **Identity documents approved** — enrollment Active (confirmed 2026-07-02).
- [x] Membership **Active**; Team ID `2RVJCYQQT9` confirmed (matches Xcode — no change needed).
- [ ] App Store Connect → Business → **Free Apps agreement Active** (accept if pending) — YOU, web.

## 2. App Store Connect setup — YOU (after approval)
- [ ] App Store Connect → **My Apps → +** → New App.
  - Platform: iOS · Name: **Chromadice** · Primary language · Bundle ID: `com.jellyfishpink.chromadice` · SKU: `chromadice` .
- [ ] Fill the listing from `app-store-listing.md` (name, subtitle, description, keywords, category, URLs).
- [ ] **App Privacy** → "Data Not Collected".
- [ ] **Age rating** questionnaire → all "None" → 4+.
- [ ] **Privacy Policy URL** → host `privacy-policy.md` (e.g. GitHub Pages / a Notion page) and paste the URL.
- [ ] Screenshots (see §4).

## 3. Prepared in the project — DONE
- [x] App icon (matte, 1024²) — generated for iOS.
- [x] Display name = "Chromadice".
- [x] Export compliance: `ITSAppUsesNonExemptEncryption = false` in Info.plist (offline, exempt crypto → no per‑build question).
- [x] Bundle ID set to `com.jellyfishpink.chromadice` (unique).
- [x] RunnerTests bundle id aligned to `com.jellyfishpink.chromadice.RunnerTests`.
- [x] Privacy policy + listing drafts in `docs/store/` (support email filled).
- [x] Launch/splash screen — branded, light+dark (`flutter_native_splash`).
- [x] Support + Privacy web pages generated in `docs/store/site/`.
- [ ] (Optional) app‑level `PrivacyInfo.xcprivacy` — plugins ship their own; add the app one only if Apple's validation flags it.

## 4. Screenshots — DONE
Generated on the simulator (clean 9:41 status bar) into `docs/store/screenshots/`:
- [x] **iPhone 6.9"** `iphone/` — 1320×2868 (iPhone 17 Pro Max): menu, game, gameover, howto.
- [x] **iPad 13"** `ipad/` — 2064×2752 (iPad Pro 13" M5): menu, game, gameover, howto.

Upload all 4 in each device class. (Re-generate anytime with the harness
`app/lib/main_shots.dart` + `scratchpad` capture scripts.)

## 5. Build & upload
- [x] Distribution signing worked; **`app/build/ios/ipa/chromadice.ipa`** is App
  Store-signed (method `app-store-connect`, profile for `com.jellyfishpink.chromadice`).
- [ ] Upload with **Transporter.app** (Mac App Store) or Xcode Organizer — YOU.
- [ ] In App Store Connect: attach the build → **Submit for Review** — YOU.
- [ ] Review is typically 24–48h (first submission can be a few days).

## Notes
- iOS has **no** Google‑Play‑style "12 testers × 14 days" gate — review only.
- TestFlight (optional) lets you/others try a build before public release.
