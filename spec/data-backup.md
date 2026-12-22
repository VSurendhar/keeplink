# Data Backup

Status: planned, not implemented.

The user can export their data to a ZIP file and import it again, from the Settings page.

## File format

- The backup is a ZIP file.
- The ZIP holds a JSON file for the text details and the preview images as separate files. Images can't be stored in the JSON itself.
- The ZIP layout:
  - `backup.json`: the text details.
  - `images/`: the preview image files.

### The JSON file

- It holds all folders, all tags and all links, saved and trashed, with the text details: folder name, tag name, URL, title and the other text fields.
- Each link has a flag that says whether it is in the trash. A trashed link is imported into the trash again, with its folder and tags.
- Folders and tags have their own generated ids, not their database ids. The ids are simple counters: folder 1, folder 2, folder 3, and tag 1, tag 2, tag 3.
- A link refers to its folder and its tags by these counter ids.
- A link refers to its preview image by the image's file name in `images/`.

### The images

- Every preview image that a link uses, saved or trashed, is copied into `images/` on export.
- If a link's preview image file is already missing from the phone, the export still succeeds and that link's image file name is left empty in `backup.json`. Such a link does not count as corrupted on import.
- On import, the images are copied into the preview image folder together with the links that use them.
- Before copying an image, check whether its file name already exists in the preview image folder:
  - **Not there**: copy it under the same name and keep the link pointing to it.
  - **Already there**: name the copy after the current time in milliseconds, keeping the file extension, copy it under that name, and point the imported link to the new name. The existing image is never overwritten.
  - If that name is taken too, wait one millisecond and take the next one. Each image gets its own name.

## Model

- The model for the JSON file lives in the settings feature and is used to serialize and deserialize it.
- Use a JSON serialization library with `build_runner` to generate the code.
- Like every model, it overrides `toString()`.

## Export folder

- This is Android only for now. iOS is out of scope until it is decided.
- When the app opens, it creates `Downloads/keep_links/exports/` by adding an empty `.nomedia` file there with `MediaStore` (relative path `Download/keep_links/exports/`). An empty folder can't be made with `MediaStore`, so the `.nomedia` file is what creates the folder. It also keeps the folder out of the gallery.
- If the `.nomedia` file is already there, nothing is added: check first, so `MediaStore` does not create a renamed copy.
- Android allows a `.nomedia` file in the Downloads collection; WhatsApp does the same.
- `MediaStore` is an Android API, so this needs a platform channel with a small Kotlin side.
- Creating it must not stop the app from starting: errors are caught and logged, per the error handling rule for startup code. Export creates the folders again if they are missing.

## Settings page

- Add two cards: **Export** and **Import**.

### Export

1. Tapping **Export** shows a dialog.
2. Confirming saves the backup as a ZIP file in `Downloads/keep_links/exports/`. The `keep_links` folder and its `exports` folder are created if they do not exist.

### Import

1. Tapping **Import** opens the file picker at the Downloads folder.
2. The picker accepts ZIP files only.
3. After a file is chosen, show a linear loading bar with the text "Import is processing."
4. Check that the file is a valid backup (see below).
5. While importing, check for duplicates (see below).
6. If the file is corrupted, show the toast "Error, the file is corrupted." For any other failure, except a duplicate, show the toast "Error, something went wrong while importing."
7. Only when every step has succeeded, including copying the images, is the import done. Then show the toast "Import done".

## File check

- The `.zip` extension is not proof of the format, so the content of the chosen file is checked.
- The file is treated as corrupted if any of these is true:
  - It is not a valid ZIP file.
  - A file inside it cannot be extracted.
  - `backup.json` is missing, is not valid JSON, or does not match the model.
  - A link refers to a folder id, tag id or image file name that is not in the backup.
- The whole file is checked before anything is written to the database or the preview image folder.

## Duplicates

- **Folder**: if a folder with the same name exists, use the existing folder.
- **Tag**: if a tag with the same name exists, use the existing tag.
- **URL**: if a saved link has the same URL, show the toast "Duplicate link found".
- **Title**: if a saved link has the same title, show the toast "Duplicate title found".
- Duplicates are checked against saved links only, and only for links that are saved in the backup. A trashed link can share its URL and title with any other link, as in the trash. See `createUrl` in `UrlStore`.
- The toast texts are the same as in the trash. See `_restoreFailureMessage` in `TrashBloc`.
- A duplicate URL or title is reported by throwing the exception, as when restoring a link from the trash. The existing folder or tags are still reused for a link that has no duplicate.

## Atomic import

- Import works like restoring a trashed link in `TrashBloc`: one store method checks everything first and runs in one database transaction. See `restoreUrl` in [trash.md](trash.md).
- The import succeeds only if every folder, tag, link and image is imported. If any step fails, nothing is imported.
- Images copied before a failure are deleted again. Any image left over is also removed by the [startup sweep](startup_sweep.md), which deletes images that no link uses.
- Every store and file call is wrapped in `try/catch` in the BLoC, per the error handling rule.
