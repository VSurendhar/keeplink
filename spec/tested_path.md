# Export and Import: Tested Paths

`[x]` = run on the phone. `[ ]` = not run. Whether a run path passed is in the [Report](#report).

Coordinates and helpers: [adb_coordinates.sh](adb_coordinates.sh). Feature spec: [data-backup.md](data-backup.md).

## Export

- [x] E1. Tapping **Export** shows the confirmation dialog
- [x] E2. **Cancel** closes the dialog and writes nothing
- [x] E3. Back button closes the dialog and writes nothing
- [x] E4. Happy path: toast, file name and location
- [x] E5. ZIP content matches the database (saved and trashed links, folders, tags, images)
- [x] E6. A second export makes a second file and keeps the first
- [x] E7. `.nomedia` exists in the export folder
- [x] E8. A preview image is missing from the phone
- [x] E9. Export with no links
- [x] E10. The export folder was deleted
- [x] E11. No temporary ZIP is left in the cache
- [x] E12. App killed during an export
- [x] E13. The export folder cannot be written
- [x] E14. Large export (4,000 links, 30 images) and a second export while it runs

## Import: happy path

- [x] I1. **Import** opens the file picker at Downloads
- [x] I2. Cancelling the picker does nothing
- [x] I3. Export, erase all, import: links, folders, tags, trash and images come back
- [x] I4. The screens show the imported data without restarting the app
- [x] I5. A valid ZIP made on a PC (different compression)
- [x] I6. A valid backup with nothing in it
- [x] I7. Extra unknown files inside the ZIP
- [x] I8. A link with an empty image name

## Import: merging with existing data

- [x] M1. The same file imported twice
- [x] M2. Same URL, different title
- [x] M3. Same title, different URL
- [x] M4. Duplicate inside one backup file
- [x] M5. Folders and tags with the same name are reused
- [x] M6. A trashed folder and tag that a saved link needs become visible
- [x] M7. A trashed link that repeats a saved link goes to the trash
- [x] M8. An image name clash does not overwrite the existing image
- [x] M9. A failed import leaves no copied images behind

## Import: file not found or not selectable

- [x] N1. No backup file in the folder
- [x] N2. The file is deleted after the picker has listed it
- [x] N3. A file that is not a ZIP cannot be chosen

## Import: corrupted file

- [x] C1. A text file renamed to `.zip`
- [x] C2. A truncated ZIP
- [x] C3. An empty (0 byte) file
- [x] C4. Damaged bytes inside an entry (CRC mismatch)
- [x] C5. A ZIP of an extracted backup folder (`backup.json` one level down)

## Import: something is missing or wrong

- [x] W1. No `backup.json`
- [x] W2. `backup.json` is not valid JSON
- [x] W3. `backup.json` is not valid UTF-8
- [x] W4. A required field is missing
- [x] W5. A field has the wrong type
- [x] W6. A link refers to a folder that is not in the backup
- [x] W7. A link refers to a tag that is not in the backup
- [x] W8. A referenced image is not in the ZIP
- [x] W9. An image name with a path (`../`)
- [x] W10. A link with an empty URL and title
- [x] W11. Two folders with the same id
- [x] W12. Any other failure (the image folder cannot be written)

## Interruptions and load

- [x] L1. Large backup: progress bar is shown and nothing else can start
- [x] L2. App killed during an import: all or nothing
- [x] L3. App process killed while the file picker is open
- [x] L4. Switching tabs while an import runs

## Not testable on this phone

- [ ] P1. Android 9 or older: permission asked on export only; refusal and "Don't ask again" (phone is Android 14)
- [ ] P2. Reinstalling does not leave a second `.nomedia` file

## Report

Run on 2026-12-23 on a moto g04s (Android 14), with a debug build of commit `bf79a47` (1.0.0+21). Import results were checked against the database and the image folder, not only the toast.

**Summary:** import behaved as specified in every error case, and export then import gave back identical data. One path failed on 2026-12-23 (E7, `.nomedia`); it was fixed and passed a re-test on 2026-12-24. The other findings are gaps the spec does not cover.

### Findings

1. **Fixed: `.nomedia` was never created** (E7). Android 11+ `MediaStore` renames a new file whose name starts with a dot, and the app then deleted the renamed file. `MainActivity.kt` now creates the file by its path, except on Android 10. See [E7 re-test](#e7-re-test).
2. **Fixed: the imported copy stayed in the cache.** `cache/import.zip` is now deleted after every import, whether it succeeds or not. A copy that fails halfway is deleted too, and one left by a killed app is removed at the next start. See [import cache re-test](#import-cache-re-test).
3. **A link with an empty URL and title is imported** (W10) with "Import done". The file check does not look at the values.
4. **Two folders with the same id are accepted** (W11). The link goes to the second folder and the first is created empty. The app never writes such a file, so this needs a hand-edited backup.
5. **Killing the app mid-export leaves the temporary ZIP in the cache** (E12). Nothing reaches Downloads, and the next start does not remove it.
6. **A pick is silently lost if Android kills the app while the picker is open** (L3). The app restarts on Home, with no toast and no import.
7. **Export has no progress indicator.** A 92 MB export took about 6 seconds with no sign that it was running. The spec asks for one only on import.

### Export
| Path | Expected | What happened | Result |
| --- | --- | --- | --- |
| E1 | Dialog "Export all data to Downloads?" | As expected | Pass |
| E2, E3 | Nothing written | No new file | Pass |
| E4 | "Export done", file in `Download/keep_links/exports/` | `keep_links_backup_20261223_100738.zip` | Pass |
| E5 | ZIP matches the database | 50 links (27 trashed), 11 folders, 6 tags, 73 tag links; with images, all 67 rows matched | Pass |
| E6 | Two separate files | Both present | Pass |
| E7 | `.nomedia` in the folder | Missing on 2026-12-23; created after the fix | Pass (re-test) |
| E8 | Succeeds, image name left empty | "Export done"; the missing image has no name in the ZIP, the other image is there, and the file imports | Pass |
| E9 | Succeeds with no links | Only `Defaults` and `Tag1`, `links: []` | Pass |
| E10 | Folder created again | Created, export saved | Pass |
| E11 | Temporary export ZIP deleted | Deleted (`import.zip`: see finding 2) | Pass |
| E12 | No broken file in Downloads | Nothing in Downloads; temporary ZIP left in cache | Note (5) |
| E13 | Error toast, no crash | "Error, something went wrong while exporting." | Pass |
| E14 | One export at a time, complete file | 4,000 links and 30 images; no second dialog opened | Note (7) |

### Import: happy path

| Path | Expected | What happened | Result |
| --- | --- | --- | --- |
| I1 | Picker opens at Downloads | As expected | Pass |
| I2 | Nothing happens | No toast, database unchanged | Pass |
| I3 | Everything comes back | "Import done"; data identical before and after, both images restored | Pass |
| I4 | Screens update at once | Home, Folders and Trash showed the data | Pass |
| I5 | Imports | "Import done" | Pass |
| I6 | Imports nothing, no error | "Import done", database unchanged | Pass |
| I7 | Extra files ignored | "Import done", unused files not copied | Pass |
| I8 | Valid, link has no image | "Import done" | Pass |

### Import: merging

| Path | Expected | What happened | Result |
| --- | --- | --- | --- |
| M1 | Duplicate toast, nothing changes | "Duplicate link found", unchanged | Pass |
| M2 | Duplicate URL toast | "Duplicate link found", unchanged | Pass |
| M3 | Duplicate title toast | "Duplicate title found", unchanged | Pass |
| M4 | Nothing imported | "Duplicate link found", unchanged | Pass |
| M5 | Same names reused | No second `Flutter Resources` folder or `flutter` tag | Pass |
| M6 | Trashed folder and tag made visible | Both changed from trashed to visible | Pass |
| M7 | Imported into the trash, not rejected | Trashed `Flutter API` added next to the saved one | Pass |
| M8 | Existing image not overwritten | Old file unchanged (same checksum); new one stored as `1798001800310.jpg` and linked | Pass |
| M9 | No copied images left | Image folder unchanged after M4 | Pass |

### Import: file not found or not selectable

| Path | Expected | What happened | Result |
| --- | --- | --- | --- |
| N1 | Nothing to pick | Picker shows "No items"; Back returns to Settings | Pass |
| N2 | No crash, nothing imported | The picker removed the file from its list at once, so the app never received it. The app's own "cannot read file" path was not reached | Pass |
| N3 | Cannot be chosen | Tapping a `.txt` did nothing | Pass |

### Import: corrupted, missing or wrong

| Path | Expected | What happened | Result |
| --- | --- | --- | --- |
| C1 to C5 | Corrupted toast, nothing changes | Corrupted toast, database and images unchanged | Pass |
| W1 to W9 | Corrupted toast, nothing changes | Corrupted toast, database and images unchanged. No `evil.jpg` was written (W9) | Pass |
| W10 | Not specified; rejecting it seems right | Imported a blank link | Note (3) |
| W11 | Not specified | Imported; one empty folder | Note (4) |
| W12 | General error toast, nothing changes | "Error, something went wrong while importing.", unchanged | Pass |

### Interruptions and load

| Path | Expected | What happened | Result |
| --- | --- | --- | --- |
| L1 | Progress bar; nothing else starts | "Import is processing."; Export, Import and Erase ignored; under a minute for 4,000 links and 30 images | Pass |
| L2 | All or nothing | Killed after the 30 images were written: no links imported, and the next start removed the images | Pass |
| L3 | Not specified | No import, no message | Note (6) |
| L4 | Import finishes | Finished and showed "Import done" after switching tabs | Pass |

### Not run

- **P1:** needs a phone or emulator with Android 9 or older.
- **P2:** needs an uninstall. A `.nomedia` owned by another app, standing in for an earlier install, was tested instead (see [E7 re-test](#e7-re-test)).
- A full phone storage was not tried.

### About this run

- The app data was backed up first and restored afterwards; the database is byte-for-byte the same as before. Test files were removed from Downloads.
- The phone had build 19. It now has the debug build 21 used for testing.
- Broken ZIPs were generated by a temporary script that is not part of the project.

## E7 re-test

Run on 2026-12-24 on the same phone, with a debug build of commit `bf79a47` plus the `.nomedia` fix.

| Case | What happened | Result |
| --- | --- | --- |
| App start | `.nomedia` created | Pass |
| File deleted, then app start | Created again | Pass |
| Folder missing, then app start | Folder and `.nomedia` created | Pass |
| `.nomedia` owned by another app | No second file; "Export done" | Pass |
| Export into the folder | "Export done" | Pass |
| Import from the folder | The picker listed the ZIP; "Duplicate link found", database unchanged | Pass |
| Gallery index | No images listed from the export folder. An image from an extracted backup was listed before | Pass |

Android 10, which still uses `MediaStore`, and Android 9 or older were not run.

## Import cache re-test

Run on 2026-12-24 on the same phone, checking `cache/` after each step.

| Case | What happened | Result |
| --- | --- | --- |
| A copy left by an earlier build, then app start | Removed | Pass |
| Import succeeds | "Import done", no `import.zip` | Pass |
| Import finds a duplicate | "Duplicate link found", no `import.zip` | Pass |
| Import of a corrupted file | "Error, the file is corrupted.", no `import.zip` | Pass |
| Export (uses the same delete helper) | "Export done", no temporary ZIP | Pass |

A copy that fails halfway was not run.
