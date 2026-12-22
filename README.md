# 🔗 Keep Links

A simple, tidy home for the links you want to keep. Save, organise, search and revisit URLs on Android and iOS.

> **Version 1.0** is out. 🎉 The long-term goal is AI-based categorisation and search for saved links, and this release lays the groundwork with a solid, offline-first core.

## ✨ What's in 1.0

- 📝 **Save links** with a title, URL, folder and tags. New folders and tags can be created on the spot.
- 📥 **Share to save** (Android): send a link from Chrome or any app and it opens the create-link form, pre-filled.
- 🔍 **Search and filter** by title or URL, and tap a tag to narrow the list.
- ↕️ **Sort** by last updated, newest created, or title (A-Z / Z-A).
- 📁 **Folders** to group links, each with its own search and sort.
- ✏️ **Edit** any saved link.
- 🗑️ **Trash**: deleted links go to the trash first. Restore them, delete them permanently, or empty it. Nothing is removed automatically.
- 🧹 **Duplicate checks** for URLs, titles, folder names and tag names.
- ⚙️ **Settings**: erase all data, and read the privacy policy.
- 🔒 **Privacy policy prompt**: you are told when the policy changes, and the app remembers which version you have seen.
- 🛡️ **Release hardening**: signed release builds, crash logging and Mixpanel analytics.

Everything is stored locally on your device. The full scope is in the [Roadmap](documents/roadmap.md).

## 🚧 Not in 1.0

Link metadata previews, AI features, favourites, theme and language options, backup, trash auto-delete, and receiving shared links on iOS. Version 2 plans are in the [Roadmap](documents/roadmap.md).

## 📦 Download

Grab the latest signed build from the [Releases](https://github.com/VSurendhar/mindful_links/releases) page. Play Store assets (screenshots, listing images and promo video) live in [`play_store/v1`](play_store/v1).

## Documentation

- [Requirements](documents/requirements.md): functional and non-functional requirements, and what is out of scope.
- [How to Set Up the Project](documents/how_to_set_up_project.md): first-time setup, including `secrets.json` and the Mixpanel token.
- [Roadmap](documents/roadmap.md)
- [Database Schema](documents/database_schema.md)

## References

- To learn about URLs and their types, see MDN's [What is a URL?](https://developer.mozilla.org/en-US/docs/Learn_web_development/Howto/Web_mechanics/What_is_a_URL).

## Development Commands

### Set Up Secrets
Build-time secrets (such as the Mixpanel project token) live in `secrets.json` at the project root. This file is gitignored, so create it from the example and fill in your own values:
```bash
cp secrets.example.json secrets.json
```

| Key              | Description                                   |
|------------------|-----------------------------------------------|
| `MIXPANEL_TOKEN` | Mixpanel project token used for analytics.    |

The values are injected at build time with `--dart-define-from-file` and read in code through `BuildConfig` (`lib/core/utils/build_config.dart`). If the flag is omitted, the values are empty strings.

### Run the Application
Install dependencies, then run the app with the secrets file:
```bash
fvm flutter pub get
fvm flutter run lib/main.dart --dart-define-from-file=secrets.json
```

Pass the same flag when building a release, e.g.:
```bash
fvm flutter build apk --dart-define-from-file=secrets.json
fvm flutter build ipa --dart-define-from-file=secrets.json
```

### Run Code Generation (`build_runner`)
Generate database code and dependency injection files while removing conflicting outputs:
```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

### Run Code Format
Format code under lib directory to maintain the uniform formatting practice
```bash
fvm dart format lib/
```