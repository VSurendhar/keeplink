# Roadmap

## Version 1

Version 1 covers only the basic CRUD operations on links.

### Included

- **Create a link**:
  - The user enters the title and the URL manually.
  - The link is saved into a folder.
  - The link can have tags, or no tags.
  - New folders and tags can be created while saving a link.
- **Receive links shared from other apps** (Android only): a link shared to the app from another app opens the create-link flow.
- **Read links**:
  - The home screen shows the saved links. The user can search them by title and URL, and tap a tag to show only its links. See [home.md](../spec/home.md).
  - The folder screen shows all folders. Tapping a folder opens a screen with the links saved in it. The user can search them by title and URL, and tap a tag to show only its links.
- **Search the trash**: the user can search the links in the trash.
- **Sort links**: on the home screen and a folder's links screen, by last updated (newest or oldest), newest created, or title (A–Z or Z–A).
- **Update a link**: edit a saved link.
- **Delete a link**: a deleted link moves to the trash folder.
- **Trash folder**: the user opens it to restore links, delete a link permanently, or empty the trash. Nothing is deleted automatically.
- **Duplicate checks**:
  - A URL that is already saved can't be saved again.
  - A title that is already used can't be used again.
  - Folder names and tag names must be unique.
- **Settings**: only the Erase All Data option.
- **Crash analytics.**
- **Analytics with Mixpanel.**
- **Developer Options tab.**
- **Logging options.**

### Not Included

- Crawling the URL for metadata: no preview image, meta title or meta description.
- AI-based operations of any kind.
- Receiving shared links on iOS.
- Favourite links. The `is_favorite` column is removed in Version 2.
- Settings other than Erase All Data:
  - Theme switching or skin changes.
  - Language selection (localization).
  - Data backup (export and import).
  - Trash retention (automatic deletion from the trash).

## Version 2

### Included

- **Fetch link metadata**: the app crawls the URL for its meta title and meta description, and pre-fills them when a link is created.
- **Description**: add a description field to the UI, which Version 1 doesn't have.
- **Data backup**: export and import.
- **Trash retention**: links are deleted from the trash automatically.
- **Startup sweep**: deletes preview images that no link uses. See [startup_sweep.md](../spec/startup_sweep.md).
- **Notifications.** Details to be decided.
- **Remove the `is_favorite` column** from the database.

### Not Included

- Language selection (localization).
- Theme switching or skin changes.
