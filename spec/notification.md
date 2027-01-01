# Link Reminders (Notify)

Status: agreed, not built.

## 1. What

The user can pick a date and time for a saved link, either while adding it or later. At that time Android shows a notification that reminds them about the link.

- **1.1** The Add Link page gets a **Notify** section, and Link Details gets a **Set Reminder** button.
- **1.2** The app asks for the permission to show notifications.
- **1.3** Android's alarm manager triggers the notification at the chosen time, also when the app is closed.
- **1.4** Tapping the notification opens that link, or a **No link found** screen if it's gone.

## 2. Why

People save links to come back to them and then forget them. A reminder brings the link back at a time the user chose, such as the evening they plan to read an article.

## 3. Scope

**3.1** In scope:

- **3.1.1** Android only.
- **3.1.2** Every saved link: new ones, and ones saved before this feature existed.
- **3.1.3** One reminder per link, shown once.

**3.2** Out of scope:

- **3.2.1** iOS. The reminder controls are hidden there.
- **3.2.2** Reminders for links in the trash.
- **3.2.3** Carrying reminders through export, import or restore from the trash.
- **3.2.4** Repeating reminders, snooze and notification action buttons.

## 4. Behaviour

### 4.1 Setting a reminder

- **4.1.1** **New link:** the Add Link page shows a **Notify** section below Tags. By default it reads "Set date and time".
- **4.1.2** **Saved link:** Link Details shows a **Set Reminder** button in the same place.
- **4.1.3** Optional. Tapping either one opens the date picker, then the time picker. Cancelling either picker changes nothing.
- **4.1.4** Past dates can't be picked.
- **4.1.5** The chosen date and time are shown in the row, with a button to clear them. Tapping the row picks again.
- **4.1.6** A saved link with a reminder still to come shows its date and time. Once the reminder has fired, the button reads **Set Reminder** again.
- **4.1.7** The choice, including clearing, takes effect when Save is tapped.
- **4.1.8** If a newly picked time has passed when Save is tapped, the link isn't saved and the toast says "Pick a time in the future".

### 4.2 Permissions

- **4.2.1** **Notifications:** Android 13 and newer ask the user. It is asked the first time the user taps the Notify row or Set Reminder, not when the app opens. Older versions allow notifications without asking.
- **4.2.2** If it is refused, no picker opens and the toast says "Allow notifications in Settings to get reminders". The link can still be saved.
- **4.2.3** **Exact alarms:** Android 12 and newer control this separately, on a system settings screen ("Alarms & reminders"), and Android 14 turns it off by default for new installs. The app opens that screen after the notification permission is granted.
- **4.2.4** If exact alarms stay off, the reminder is still set, as an inexact alarm. It can arrive late, and a toast says so.

### 4.3 The notification

- **4.3.1** Title: the link's name. Text: the URL.
- **4.3.2** Channel: "Link reminders".
- **4.3.3** Tapping it opens the link in Link Details, whether the app was open, in the background or closed.
- **4.3.4** If the link is in the trash or no longer exists, a **No link found** screen opens instead, with a button back to Home.

### 4.4 What happens to a reminder

| Event | Result |
|---|---|
| The link is moved to the trash | Its reminder is cancelled, and a notification already showing is removed |
| The link is restored | The reminder does not come back |
| Data is exported | Reminders are not included |
| Data is imported | Imported links have no reminder |
| Erase All Data | All reminders are cancelled |
| The link is edited | The reminder stays, with the new name and URL |
| A folder or tag is deleted | No change |
| The phone restarts or the app is updated | Reminders stay |

Restored and imported links are saved links again, so a new reminder can be set on them from Link Details.

## 5. How

### 5.1 Packages

- `flutter_local_notifications` (23.2.0 when this was written): shows the notification and schedules it with Android's `AlarmManager`. It also restores the alarms after a restart, so no Kotlin code is needed.
- `timezone`: required by the plugin's scheduling call. A one-off reminder is a fixed moment, so it is scheduled in UTC and the phone's time zone name isn't needed.

### 5.2 Android setup

- `build.gradle.kts`: turn on core library desugaring, which the plugin requires. `compileSdk` is already 37.
- `AndroidManifest.xml`:
    - Permissions: `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`.
    - Receivers: the plugin's `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`.
- A white, transparent small icon in `res/drawable`, kept in release builds.
- `SCHEDULE_EXACT_ALARM` is used, not `USE_EXACT_ALARM`: Google Play allows the second one only for apps such as alarm clocks and calendars.

### 5.3 Storage

No database change, so no migration. The plugin keeps the scheduled reminders itself:

- The notification id is the link's id. `createUrl` already returns it.
- The payload holds the link's id and the reminder time. Link Details reads the time back from the pending reminders, because the plugin doesn't report it otherwise.

### 5.4 Code

- `lib/features/notification/service/notification_service.dart`: a `@lazySingleton` `NotificationService`, the only code that uses the plugin. It initializes it, asks for the permissions, schedules, finds the pending reminder of a link, cancels one, cancels all, and reports taps. It lets errors propagate.
- **Link form:** the chosen time goes in `LinkFormSuccessState`, loaded from the pending reminder when editing. New events and actions handle the permission, the pickers and clearing. Dates are formatted with `MaterialLocalizations`.
- **Saving:** save the link first, then schedule, reschedule or cancel. If that fails, the link stays saved, the page closes, and the toast says "Link saved, but the reminder couldn't be set".
- **Trash:** `LinkFormBloc` cancels the reminder after `moveUrlToTrash` succeeds.
- **Erase All Data:** `AppSettingsBloc` cancels all reminders after `clearAll` succeeds. The Developer Options seeding does the same.
- **Taps:** handled in `app.dart`, like shared links. If the tap started the app, it is read with `getNotificationAppLaunchDetails()`. The link is found with `findUrlById`, and `trash` is checked.
- **No link found:** a simple page in `lib/features/notification/view/`.
- **Errors:** handled in the BLoCs and Cubits, following the project's error handling rule. Initialization runs before `runApp`, so it catches and logs its own errors.

### 5.5 Limits

- Some phone makers stop background apps to save battery, and reminders can then be late or missing. The app can't prevent this. See <https://dontkillmyapp.com>.
- Force-stopping the app from the phone's Settings removes its alarms until the app is opened again.

## 6. Decisions

1. The notification permission is asked on the first tap of the Notify row or Set Reminder.
2. A tap on the notification opens Link Details.
3. Saved links, including older ones, get a Set Reminder button.
4. When "Alarms & reminders" is off, which is the default on Android 14, the reminder is still set and the user is warned that it may be late (4.2.4).

## 7. Tasks

The tasks are in the order to build them. After each one, run `dart analyze` on the changed files. Run `build_runner` after adding or changing an injectable class.

### Setup

- [ ] **7.1** Add `flutter_local_notifications` and `timezone` to `pubspec.yaml`.
- [ ] **7.2** Make the Android changes in 5.2, and check that debug and release builds still build and start.

### Service

- [ ] **7.3** Create `NotificationService`: initialize the plugin and the channel, and initialize it in `bootstrap`.
- [ ] **7.4** Add the permission requests (4.2).
- [ ] **7.5** Add schedule (exact, or inexact as the fallback), find pending, cancel and cancel all. Check on a phone that a reminder arrives with the app closed.

### Link form

- [ ] **7.6** Add the Notify section for new links on Android: the row, the pickers, the chosen value and clearing (4.1).
- [ ] **7.7** Add Set Reminder to Link Details, showing a pending reminder's time (4.1.2, 4.1.6).
- [ ] **7.8** Ask for the permissions from the row and the button, with the toasts in 4.2.
- [ ] **7.9** Schedule, reschedule or cancel on Save, including the past-time check (4.1.8) and the failure toast (5.4).

### Lifecycle

- [ ] **7.10** Cancel the reminder when a link is moved to the trash.
- [ ] **7.11** Cancel all reminders on Erase All Data and on Developer Options seeding.
- [ ] **7.12** Build the No link found screen (4.3.4).
- [ ] **7.13** Open the link or that screen when a notification is tapped, from each of: app open, in the background and closed.

### Release

- [ ] **7.14** Mention reminders in the privacy policy: they are kept on the phone and nothing is sent anywhere. Update `documents/roadmap.md`.
- [ ] **7.15** Check on a phone, in a release build:
    - Permission granted and refused, and exact alarms on and off.
    - A reminder on a new link and on a link saved before the update.
    - A reminder with the app open, in the background and swiped away.
    - A reminder set before a restart and due after it.
    - Tapping the notification for a saved link and for a missing one.
    - Tapping it after changing the skin, if the build has a launcher icon per skin. The tap opens the app through its launcher entry, which changes with the skin.
