# Release checklist

Nothing in this project submits anything. Each store needs the director's own account, agreement and payment.

## Before any store

- [ ] An Emirati reader goes through the folklore figures, clothing and places. This is the one that matters most.
- [ ] Five or more people who know nothing about it play from the start while somebody watches in silence. Time them.
- [ ] Somebody listens to all of it on speakers and headphones.
- [ ] Decide the price, and whether the publisher name is Bintaryam. The app identifier `com.bintaryam.theredisland` cannot change once an app is live.

## Steam

1. Join Steamworks, pay the app fee, and create the app. Valve asks for a store page to be public for at least two weeks before release.
2. The "Windows Demo" preset still holds the whole game: decide what a demo stops at before using it. `tools/export_stores.sh Linux Windows "Windows Demo" macOS`
3. Upload `store/art/steam_*`, `store/art/screenshots/` and `store/art/trailer/the_red_island.mp4` (filmed by `tools/trailer.gd`). Text is in [STORE_TEXT.md](STORE_TEXT.md).
4. Steam Cloud: use Auto-Cloud on `red_island_dreams.json`, in Godot's `app_userdata/The Red Island` folder. Leave the settings file out.
5. Run it once on a real Windows machine and a Steam Deck. An unsigned Windows program may show a warning outside Steam.
6. A macOS build outside Steam must be signed and notarized with an Apple developer account.

Ship the `GODOT-*.txt` and `OFL.txt` notices beside every build: the credits screen cannot show them.

There are no achievements and no Steam library in the build. Both can come later without touching saves.

## Google Play

1. Install the Android SDK (platform 35, build-tools 35) and set both SDK paths in Godot's editor settings.
2. Make a release key once, keep it out of the repository, and back it up. Losing it means losing the app.
3. Give Godot the key with `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD`, install the Android build template, then `tools/export_stores.sh "Android Play Store"`.
4. A new personal developer account must run a closed test with testers for two weeks before release. Check the current rule in the Play Console.

## App Store

1. `tools/export_stores.sh iOS` writes an Xcode project to `build/ios/`.
2. On a Mac, open it, choose your team in place of the zeros, and archive. This step cannot be done on Linux.
3. Test on a real iPhone and iPad first. TestFlight is the easy way.
