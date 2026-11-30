# MaydonGo

Booking mini football pitches in Uzbekistan. Players find a pitch on the map, see which hours are free and book a slot. Pitch owners manage their fields and bookings in the same app.

The Flutter client talks to the MaydonGo REST API (`api.maydongo.uz`) and a WebSocket for chat.

## Two roles in one app

**Players**
- Map of pitches with markers, distance from you and directions in Google or Yandex Maps
- Pitch page: photos, price, sub-fields, free time slots for each day
- Booking and booking history, saved pitches
- Clubs: create a team, invite teammates, team chat over WebSocket
- Tournaments, quizzes and a coin ranking to keep people coming back
- Phone sign-in with SMS code

**Pitch owners**
- Add a pitch with a location picker on the map
- Several sub-fields under one pitch, each with its own slots
- Calendar of bookings and a list of upcoming ones
- Dashboard with the day's numbers

Also: Uzbek, Russian and English, local notifications, in-app review prompt.

## Stack

| | |
|---|---|
| State | flutter_bloc (one Cubit per feature) |
| Navigation | go_router |
| Network | dio, WebSocket |
| Maps | google_maps_flutter, geolocator |
| Other | table_calendar, flutter_chat_ui, flutter_local_notifications, shared_preferences |

## Structure

```
lib/src/
  common/   models, API and WebSocket services, router, theme, l10n, shared widgets
  user/     player screens and their cubits (home, stadiums, booking, clubs, profile)
  owner/    owner screens and cubits (dashboard, add stadium, slots, calendar)
```

Players and owners live in separate folders, so each side can change without breaking the other. The common folder holds what both use.

## Running

```bash
flutter pub get
flutter run
```

You need your own Google Maps API key in `android/app/src/main/AndroidManifest.xml` and `ios/Runner/AppDelegate.swift`. Restrict it to the app's package name and SHA-1 in Google Cloud Console.
