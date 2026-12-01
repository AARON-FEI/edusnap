# EduSnap

EduSnap is an offline photo journal built for the Itchi Flutter workshop.

## Run locally

Use Flutter 3.47 with Dart 3.13.7 or newer. `flutter doctor` checks which device toolchains are available on your machine.

```sh
flutter pub get
flutter run -d chrome
```

`flutter pub get` installs the packages needed by the project. `flutter run -d chrome` builds and opens the browser preview. Use `flutter devices` to list targets and replace `chrome` with your device ID to run on Android or iOS.

## Workshop checkpoints

| Session | What to verify |
| --- | --- |
| L1 | Run the project from a clean clone. Find the separate model, page controllers and shared components under `lib/`. The workshop branch is `dev/aaron-fei`. |
| L2 | Open an entry and edit it using the prefilled form. Confirm the detail and list both show the change. Try saving a blank title and swipe left on a card to delete it. |
| L3 | Attach a photo, restart, and reopen the entry. Switch languages in Settings. Cancel the first clear attempt, then confirm twice and check that the storage display reads `0 KB`. |
| L4 | Compare the app colors with `assets/icon.png`, reinstall to see the new launcher icon, check the version and build number, and try native Back and folding on an iPhone Duo. |

Run `flutter test` to exercise the app behavior and `flutter analyze` to check the Dart code.

## Try the app

- Open one of the sample entries, then edit it from its detail page.
- Add an entry with a title, an optional note and a photo. Reload the app to check that it was saved.
- Swipe an entry left and confirm to delete it.
- In Settings, switch between English and Traditional Chinese, check the version and disk usage, or clear the journal. Format asks for confirmation twice.

Entries and the language preference are stored on the device. Android and iOS keep photo copies in the app's private storage. The browser preview keeps them in that browser's storage for the same site.

Traditional Chinese text uses the bundled [Noto Sans TC](https://fonts.google.com/noto/specimen/Noto+Sans+TC) fallback. Its license is in `assets/fonts/NotoSansTC-OFL.txt`.

## Project structure

- `lib/Models` defines the saved entry and form result.
- `lib/Pages` keeps each screen next to its controller. The Home controller owns the list, so edits appear in both Detail and Home.
- `lib/Component` contains the reusable entry card and photo preview. `lib/Utils` covers storage and platform integration.

Settings reads the version and build number from the running application. Change `version` in `pubspec.yaml` and rebuild to verify the display. The launcher artwork starts with `assets/icon.png`. After replacing the source, run `dart run flutter_launcher_icons` to regenerate the platform resources.

The iPhone Duo integration uses the course's [native Flutter plugin](https://github.com/itchitechhk/itchi_flutter_duo_layout). Verify the right-side Back button and unfolded layout on a supported iPhone Duo simulator or device. Standard devices keep Flutter navigation.
