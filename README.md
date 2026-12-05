# Coffee Shop App
A Flutter app with a menu screen and a light/dark theme toggle.

## Lab 5: Firebase

Email/password sign-in, profiles in Cloud Firestore, online/offline status in
the Realtime Database, Coffee Buddies, and chat.

Security rules: [`firestore.rules`](firestore.rules) and
[`database.rules.json`](database.rules.json).

### (a) Why two databases?

Presence is a tiny value that changes all the time, and the Realtime Database
has `onDisconnect()`, so the server can mark a user offline even when the phone
loses signal. Profiles are records that we want to sort and query (for example
`orderBy('name')`), which is what Firestore's collections of documents are for.

### (b) Which line stops user A from editing user B's profile?

`request.auth.uid == userId` in the `allow create, update` rule for
`users/{userId}`. Without it, any signed-in user A could overwrite B's profile,
as long as the data they sent kept B's `userId` and had a valid name.

### Bonus: chat rules

Only a user whose uid is one of the two parts of `chatId`
(`request.auth.uid in chatId.split('_')`) can read or create its messages, so a
third user is kept out.

## Lab 6: Sensors and location

- **Sensor Lab** (My Profile, sensors icon): live accelerometer and gyroscope
  readings, plus calibration. Lay the phone flat with the screen up before
  calibrating; any other pose is refused.
- **Shake to Surprise Me** (menu screen): shake the phone to get a random drink.
- **Cafes Near You** (menu screen, cup icon): cafes sorted by distance, with
  Check In enabled only within 100 m and with Precise location. The coordinates
  in [`lib/cafe.dart`](lib/cafe.dart) are placeholders.

## Animations

- **Explicit:** the Start screen logo pulses with an `AnimationController` and a
  `ScaleTransition` ([`lib/pulsing_logo.dart`](lib/pulsing_logo.dart)).
- **Implicit:** the favorite heart pops with an `AnimatedSwitcher`
  ([`lib/favorite_button.dart`](lib/favorite_button.dart)).
- **Hero:** tapping a drink flies its picture to the detail screen
  ([`lib/drink_detail_screen.dart`](lib/drink_detail_screen.dart)).
