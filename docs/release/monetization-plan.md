# Monetization plan

The owner's answers are in docs/VISION.md, "Monetization (answers)". This file is the plan built on them. Nothing
here is live yet.

## The decisions
- **Goal:** some side income. No ads, no in-app currency, no grind.
- **Model:** a free demo and a paid full game, $2.99, sold as two separate versions. The game has no payment code.
- **Stores:** itch.io and Google Play.
- **Demo:** the first three trip cities (Hometown, Chicago, Memphis) with their story. Everything after Memphis
  and all of Legends shows a GET THE FULL GAME screen.
- **The full copy goes private:**
  - the GitHub repo becomes private
  - the GitHub Pages site comes down
  - the owner plays the full web build on a restricted itch.io page

## Why the order matters
- The owner plays the web build on the tablet today, from GitHub Pages. That site stays up until the restricted
  itch.io page works on the tablet.
- The repo is public today, with no LICENSE file, so it is all rights reserved but readable by anyone. Making it
  private is a GitHub setting only the owner can change (Settings, General, Danger Zone, Change visibility). The
  owner's tablet ZIP download keeps working while they are signed in to GitHub.
- Earlier builds may already have been copied by someone. That can't be undone, but it matters little: future
  content and updates go only to the paid build.

## What the game needs (code)
1. **One switch for the two builds.** The demo is the same project with a build flag: a Godot export feature tag
   `demo`, read once (`OS.has_feature("demo")`) by one small static script (e.g. `scripts/edition.gd`). There are
   no two copies of the code, and test flags `--demo` / `--full` exist.
2. **Locks in the demo:**
   - the trip map stops after Memphis
   - LEGENDS is shut
   - Quick Game offers only the gym, the blacktop and the three demo cities' courts and crews
   - the locker shows its rewards but can't reach the later ones
   - every lock opens the GET THE FULL GAME screen (store link, what's in the full game)
3. **GET THE FULL GAME screen:** a new screen built in code like the others. It has the store button (itch or
   Play, chosen by build) and a BACK button.
4. **Save transfer (owner: a transfer code):** the demo and the paid game are different apps on Android and
   different pages on the web, each with its own storage. The demo's GET THE FULL GAME screen gets COPY SAVE (a
   text code of the trip save, the stars and the settings, with a check sum); the full game's title gets PASTE
   SAVE (shows what it holds, asks before it replaces anything). Works on web and Android.
5. **Build scripts:**
   - `tools/build_web.sh` and `tools/build_android.sh` get `--demo`
   - file names gain `-demo`
   - `--publish` to gh-pages is retired once Pages comes down
   - itch.io uploads are done by hand (`UPLOAD.md`), or with itch's `butler` tool and the owner's API key (given
     only through an environment variable)
6. **Google Play technical needs:**
   - Play wants an Android App Bundle (AAB), not an APK, and new apps and updates must target Android 16
     (API level 36) from August 31, 2026.
   - The project exports with Godot 4.3's non-Gradle build today, which targets a lower API level.
   - So the Play build needs Godot's Gradle build (the Android build template) with target SDK 36, or a newer
     Godot. A tech check task finds out which works with our 4.3 project.
   - The itch APK can stay as it is.

## Store work (owner's side, with our help)
- **itch.io:**
  - one public page: the free demo (web + APK, marked as a demo) and the paid full download ($2.99 minimum),
    built from `docs/release/itch_page.md`
  - one restricted page for the owner's full web copy
  - itch takes a revenue share the seller sets (10% by default)
- **Google Play:**
  - a developer account ($25 once) with a payments profile for the paid app, and identity verification
  - the release key, made once on a computer (`docs/release/ANDROID.md`)
  - a privacy policy page: the game collects nothing, so it is short
  - the Data safety form ("no data collected")
  - the content rating questionnaire
  - store listing art, which we have
  - new personal accounts must run a closed test with at least 12 testers for 14 days before going public
  - Google keeps 15% of sales
  - two apps: `io.github.kirmalo.roadtriphoops.demo` (free) and `io.github.kirmalo.roadtriphoops` (paid)
- **Money:** taxes, payout details and tax forms are the owner's side on both stores.

## Steps (in this order)
1. **M-1** (team): the edition switch, the demo locks, the GET THE FULL GAME screen and the `--demo` builds. QA
   plays the demo through Memphis and checks every lock. Web and APK, demo and full.
2. **M-2** (owner): make the itch.io account and pages. We upload the full web build to the restricted page, and
   the owner checks it plays on the tablet.
3. **M-3** (owner): make the repo private. We take the Pages site down (delete the `gh-pages` branch only after the
   owner says the itch copy works) and update CLAUDE.md, UPLOAD.md and the build scripts.
4. **M-4**: the itch.io public page goes live (demo + paid full).
5. **M-5** (team): the Play build check (Gradle, API 36, AAB, signing) and the privacy policy page.
6. **M-6** (owner): the Play account, the release key, the closed test (12 testers, 14 days), then both apps go
   live.

Owner: the monetization code (M-1, M-5) starts after Phase 13 (basketball intelligence), so the first paid
version ships with it. The owner can make the itch.io and Google Play accounts meanwhile (M-2, the account part of
M-6).

## Open questions for the owner
- Whether to ever add later paid content (e.g. a Legends expansion) is left for later.
