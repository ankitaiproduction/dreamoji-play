# Dreamoji Play

A premium-looking Flutter music player for Android with an animated emoji
stage. Built to be written on a phone and built for free by GitHub Actions.

## What is inside

| Path | What it does |
| --- | --- |
| `lib/main.dart` | App start, providers, theme |
| `lib/theme/app_theme.dart` | Colours, fonts, slider and snackbar styling |
| `lib/models/song.dart` | One track |
| `lib/data/emoji_sets.dart` | The six emoji stages and the song-to-stage rule |
| `lib/services/song_repository.dart` | Reads songs from the phone (on_audio_query) |
| `lib/services/player_controller.dart` | Play, pause, next, previous, shuffle, repeat, +/-10s |
| `lib/services/favourites_store.dart` | Favourites saved with SharedPreferences |
| `lib/services/lyrics_store.dart` | LRC parsing, saving and line timing |
| `lib/screens/home_screen.dart` | Song list, filters, shuffle all |
| `lib/screens/now_playing_screen.dart` | Artwork, emoji stage, lyrics, controls |
| `lib/widgets/emoji_stage.dart` | The floating emoji animation |
| `lib/widgets/player_controls.dart` | Slider and both button rows |
| `lib/widgets/lyrics_view.dart` | Auto-scrolling, highlighted lyrics |
| `lib/widgets/song_tile.dart` | One row of the song list |
| `lib/widgets/mini_player.dart` | Bottom bar on the song list |
| `android_manifest/AndroidManifest.xml` | Permissions + app label, copied into the build |
| `.github/workflows/build-apk.yml` | Builds the APK on GitHub's servers for free |
| `docs/lrc_example.txt` | A sample LRC lyrics file to copy the format from |

The `android/` folder is not stored here on purpose: the workflow creates it
with `flutter create` on every build, so it always matches the current Flutter
version.

## How to build

1. Push this folder to a GitHub repository (branch `main`).
2. Open the repository's **Actions** tab, pick **Build Dreamoji Play APK**.
3. When it turns green, open the run and download the artifact
   `dreamoji-play-apk`.
4. Unzip it on the phone and install `app-arm64-v8a-release.apk`.

## Notes

* The release APK is signed with the debug key. That is fine for installing it
  yourself and for sharing it directly, but a store upload needs your own
  keystore.
* Google Fonts downloads the Outfit font the first time the app runs, so the
  first launch needs internet. After that it is cached.
* The download button is a placeholder until online streaming arrives in v2.
