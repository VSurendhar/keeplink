# Data Backup

Status: built, not yet checked on a device (task 12). Checked tasks are done.

## Goal

The user can export their data to a ZIP file and import it again, from the Settings page. This is Android only for now. iOS is out of scope until it is decided.

## Decisions

- **Android 9 and older:** `MediaStore.Downloads` exists only from Android 10 (API 29). Older versions use normal files in the public Downloads folder, with the storage permission (`WRITE_EXTERNAL_STORAGE`, declared with `maxSdkVersion="28"`). It is asked only on export, never when the app opens. A refusal doesn't stop the app. If it is refused with "Don't ask again", Android shows no dialog, so the user has to allow it in the phone's Settings.
- **Export texts:** the dialog says "Export all data to Downloads?". The toasts are "Export done", "Allow storage access in Settings to export." (permission refused) and "Error, something went wrong while exporting."

## Tasks

The tasks are in the order to build them. After each one, run `dart analyze` on the changed files. Run `build_runner` after any change to a model, the DAO or an injectable class.

### Foundation

1. [x] **Dependencies:** add `archive` (ZIP), `json_annotation` and `json_serializable` (dev) to `pubspec.yaml`.

2. [x] **Backup models** in `lib/features/settings/models/`, one class per file: the backup root, folder, tag and link. Each is generated with `json_serializable` and overrides `toString()`.
    - `backup.json` holds all folders, tags and links, saved and trashed, with their text details: folder name, tag name, URL, title and the other fields, including `createdAt` and `updatedAt`.
    - Folders and tags have counter ids made for the backup (1, 2, 3, ...), not their database ids. A link refers to its folder and tags by these ids.
    - Links, folders and tags each have a trash flag.
    - A link refers to its preview image by file name in `images/`, or has none.
    - The ZIP layout is `backup.json` plus the `images/` folder. Images can't be stored in the JSON.

3. [x] **Store: reading for export.** Add one `UrlStore` method that returns all links, folders, tags and `url_tag` rows, saved and trashed, in one transaction. Implement it in `UrlDao`, `DatabaseUrlStore` and `MockUrlStore`.

4. [x] **Store: importing.** Add one `UrlStore` method that imports the backup data in one transaction, like `restoreUrl` (see [trash.md](trash.md)). Implement it in both stores.
    - A folder or tag with the same name as an existing one, trashed or not, is reused. Otherwise it is created with the backup's trash flag.
    - A trashed folder or tag that a saved link needs is made visible again.
    - A trashed link is imported into the trash, with its folder and tags.
    - A saved link with the same URL as a saved link throws `DuplicateUrlException`. One with the same title throws `DuplicateTitleException`. The URL is checked first. See `createUrl`.
    - Trashed links aren't checked, since they can repeat in the trash.
    - Any failure, including a duplicate, imports nothing.

### Android side

5. [x] **Export folder.** Add a platform channel with a small Kotlin side (`MainActivity.kt`) and its Dart class in `lib/core/data/files/`.
    - When the app opens, create `Downloads/keep_links/exports/` with an empty `.nomedia` file, which keeps the folder out of the gallery. The file is created by its path. Android 10 can't write to Downloads that way, so it uses `MediaStore` (which can't make an empty folder; Android 11 and newer would rename the file).
    - On Android 9 or older, this is skipped until the storage permission is granted.
    - Export adds the file too, on every Android version, if it is missing.
    - On Android 10, check first, so `MediaStore` doesn't add a renamed copy. The app may not see a file that an earlier install made, so a renamed copy is removed again.
    - A failure is logged and doesn't stop the app from starting.

6. [x] **Saving and picking files** on the same channel:
    - Save a ZIP file into `Downloads/keep_links/exports/` with `MediaStore`, creating the folders if they are missing.
    - Open the file picker at the Downloads folder, for ZIP files only. Return a readable copy of the chosen file, or nothing if the user cancels.

### Export

7. [x] **Export service** in `lib/features/settings/service/`.
    - Read the data (task 3) and map it to the models with counter ids.
    - Copy every preview image that a link uses, saved or trashed, into `images/`.
    - If a link's image file is already missing from the phone, the export still succeeds and that link's image name is left empty.
    - Build the ZIP in a temporary file and save it (task 6). Images are streamed from disk, so neither they nor the ZIP are held in memory.

8. [x] **Export card** on `AppSettingsPage`, with its events, state and actions in `AppSettingsBloc`.
    - Tapping **Export** shows a dialog. Confirming runs the export.
    - A second export or import can't start while one is running.
    - The BLoC catches and logs errors, then shows a toast.

### Import

9. [x] **File check** in an import service in `lib/features/settings/service/`. The `.zip` extension is not proof of the format, so the content is checked. The file is corrupted if any of these is true:
    - It is not a valid ZIP file.
    - A file inside it can't be extracted.
    - `backup.json` is missing, is not valid JSON, or does not match the model.
    - A link refers to a folder id, tag id or image file name that isn't in the backup.
    - An image name contains a path, such as `../`.

    The whole file is checked before anything is written to the database or the preview image folder. A link with an empty image name is valid.

10. [x] **Images and import.** In the same service:
    - Copy the images into the preview image folder through `PreviewImageStorage`.
    - If a file name is **not there**, keep it. If it is **already there**, name the copy after the current time in milliseconds, keeping the extension, and point the imported link to the new name. If that name is taken too, wait one millisecond and take the next one. An existing image is never overwritten.
    - Then import the data (task 4).
    - If anything fails, delete the images copied in this run. The [startup sweep](startup_sweep.md) removes any left over.
    - Delete the picked file's copy in the cache, whether or not the import succeeds. A copy left by a killed app is removed at the next start.

11. [x] **Import card** on `AppSettingsPage`.
    - Tapping **Import** opens the file picker (task 6). Cancelling does nothing.
    - After a file is chosen, show a linear loading bar with the text "Import is processing."
    - The BLoC catches and logs errors, then shows one toast:

    | Result | Toast |
    | --- | --- |
    | Everything imported, images too | Import done |
    | Corrupted file | Error, the file is corrupted. |
    | Duplicate URL | Duplicate link found |
    | Duplicate title | Duplicate title found |
    | Any other failure | Error, something went wrong while importing. |

    The duplicate texts match `_restoreFailureMessage` in `TrashBloc`.

### Finish

12. [ ] **Check on a device:**
    - Export, erase all data, import: links, folders, tags, trashed links and images come back.
    - Importing the same file again shows a duplicate toast and changes nothing.
    - A renamed text file, a truncated ZIP and a ZIP without `backup.json` each show the corrupted toast and change nothing.
    - Exporting with a missing preview image succeeds, and that file imports.
    - An image name clash doesn't overwrite the existing image.
    - Reinstalling the app doesn't leave a second `.nomedia` file.
    - On Android 9 or older, the permission is asked on export and not when the app opens. A refusal shows the permission toast, also after "Don't ask again".

13. [x] **Docs:** update the status here, and task 4 in [trash.md](trash.md), which says trashed links aren't in exports.
