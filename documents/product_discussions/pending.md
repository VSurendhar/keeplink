# Pending

Status: what is still missing from Version 1, compared with [roadmap.md](../roadmap.md).

## Not started

1. **Show the links inside a folder.**
   - Tapping a folder does nothing. `_onFolderItemClicked` in `folder_bloc.dart` is empty.
   - The `NavigateToFolderUrlsScreen` action exists, but nothing sends it.
   - There is no folder links screen.
2. **Receive links shared from other apps.**
   - There is no sharing package in `pubspec.yaml`.
   - There is no share (`SEND`) intent filter in `AndroidManifest.xml`.
3. **Crash analytics.**
   - There is no crash reporting package.
   - `firebase_analytics.dart` has only empty methods.

## Partly done

4. **Mixpanel analytics.**
   - Mixpanel is set up and starts with the app.
   - No events are tracked in any screen. Only the test button in Developer Options sends one.
   - Add a `trackXxxEvent()` method in `AppAnalytics` for each event. Don't call `trackEvent` with raw event names from the screens.
5. **Settings.**
   - Version 1 has only **Erase All Data**.
   - The page also shows the **Theme**, **Language** and **Data backup** (export and import) cards. Hide them, the same way the trash retention card is hidden with `_showTrashRetentionCard = false`.

## Checks

- **Link details** on a device: tapping a link opens it in the link form, Save is enabled only after a change, saving updates the link, and the trash icon moves it to the trash.
- **Home task 6.1** in [home.md](home.md): check on a device that a trashed link disappears from Home and a restored one comes back.
- **Startup sweep**: approved, to do later. See [startup_sweep.md](startup_sweep.md). The link form no longer deletes preview images, so until the sweep is built, replaced images stay on the device.

## Done

- Creating a link, with folders and tags, including creating new ones while saving.
- Opening a saved link in the link form (`LinkFormPage`, titled "Link Details") to update it or move it to the trash.
- Duplicate checks for URLs, titles, folder names and tag names.
- The Home screen. See [home.md](home.md).
- The folder list.
- The trash page. See [trash.md](trash.md).
- Erase All Data.
- Developer Options and logging.

## Suggested order

1. Check link details and Home task 6.1 on a device.
2. Show the links inside a folder (item 1).
3. Hide the unused Settings cards (item 5).
