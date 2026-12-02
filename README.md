# Volt Circuit Tech

Flutter starter app for SWE 483, Group 02. The app uses the course Supabase API for authentication, catalog browsing, favorites, cart, and order requests. See the [project brief](docs/project-brief.pdf) for requirements and the [team guide](docs/team-guide.md) for file ownership and the demo.

## Run on Android

1. Install Flutter 3.50.1 or newer using the [Flutter SDK guide](https://docs.flutter.dev/install/manual) and the Flutter plugin in Android Studio. Run `flutter doctor` to check your setup.
2. Clone this repository and open its root folder in Android Studio.
3. Copy `supabase.example.json` to `local.supabase.json`. Fill in the two values from the original API guide shared privately with the group. The local file is ignored by Git.
4. Run `flutter pub get`. Start an emulator from Device Manager or connect an Android phone.
5. Open **Terminal** in Android Studio and run:

   ```sh
   flutter run --dart-define-from-file=local.supabase.json
   ```

The shared **Vitrine App (course API)** run configuration uses the same settings. If the Flutter plugin reports that the entry point is outside the project, use the terminal command above.

Sign in with the GRP02 customer account from the private course materials.

## API references

- [Student API guide](docs/student-api-guide.md) with placeholders for course connection and login details.
- [Postman collection](docs/vitrine.postman_collection.json). After importing, set `BASE_URL` and `ANON_KEY` from the private guide. In the login request use the GRP02 customer account, replace the password placeholder, then set `ACCESS_TOKEN` from the response.

Run `flutter test` and `flutter analyze --no-fatal-infos` before opening a pull request. The starter retains its original Material imports, which Flutter reports as informational deprecations.
