# Pending

Status: what is still missing from Version 1, compared with [roadmap.md](../roadmap.md).

## Not started

1. **Open a link (link details page).**
   - Tapping a link on Home does nothing. `dashboard_page.dart` has the TODO "Wire it when the link preview page is available."
   - `lib/features/link_details/` has only empty folders.
   - Editing and deleting a link will start from this page, so build it first.
2. **Update a link.** `AddNewLinkPage` can only create a link. It has no edit mode.
3. **Delete a link (move it to the trash).**
   - `UrlStore.moveUrlToTrash()` exists, but no screen calls it.
   - The trash page works, but nothing in the app can put a link in the trash yet.
4. **Show the links inside a folder.**
   - Tapping a folder does nothing. `_onFolderItemClicked` in `folder_bloc.dart` is empty.
   - The `NavigateToFolderUrlsScreen` action exists, but nothing sends it.
   - There is no folder links screen.
5. **Receive links shared from other apps.**
   - There is no sharing package in `pubspec.yaml`.
   - There is no share (`SEND`) intent filter in `AndroidManifest.xml`.
6. **Crash analytics.**
   - There is no crash reporting package.
   - `firebase_analytics.dart` has only empty methods.

## Partly done

7. **Mixpanel analytics.**
   - Mixpanel is set up and starts with the app.
   - No events are tracked in any screen. Only the test button in Developer Options sends one.
   - Add a `trackXxxEvent()` method in `AppAnalytics` for each event. Don't call `trackEvent` with raw event names from the screens.
8. **Settings.**
   - Version 1 has only **Erase All Data**.
   - The page also shows the **Theme**, **Language** and **Data backup** (export and import) cards. Hide them, the same way the trash retention card is hidden with `_showTrashRetentionCard = false`.

## Checks

- **Home task 6.1** in [home.md](home.md): check on a device that a trashed link disappears from Home and a restored one comes back. This needs item 3 first.
- **Startup sweep**: approved, to do later. See [startup_sweep.md](startup_sweep.md).

## Done

- Creating a link, with folders and tags, including creating new ones while saving.
- Duplicate checks for URLs, titles, folder names and tag names.
- The Home screen. See [home.md](home.md).
- The folder list.
- The trash page. See [trash.md](trash.md).
- Erase All Data.
- Developer Options and logging.

## Suggested order

1. Link details page (item 1).
2. Update a link (item 2) and delete a link (item 3), from the link details page.
3. Then check Home task 6.1.
