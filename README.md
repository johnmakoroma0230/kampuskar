# KampusKar 🚕

**Safe, fair rides for campus life.** KampusKar is a Flutter mobile app that connects students, lecturers and staff with verified kekeh, taxi and private-car drivers. The pilot runs at Limkokwing University of Creative Technology, Sierra Leone. Passengers see the fare before they ride, and every trip is recorded with the driver's details. Shared "board and go" departures after classes let passengers split the fare.

> COMM 231 / PROG 202 group project: BSEM Group 8, Limkokwing University, Sierra Leone.

---

## Features

| Area | What it does |
|---|---|
| Accounts | Register as a passenger or driver, log in with a Sierra Leone phone number, reset a password with an SMS code |
| Booking | Choose a pickup point, destination and vehicle; pick a private or shared ride; see a live fare estimate |
| Fare model | Base fare + rate per km, with a minimum fare. Kekeh SLE 15 + 6/km, taxi SLE 25 + 10/km, private car SLE 40 + 14/km |
| Shared rides | Equal fare split, capped at the vehicle's safe seat limit (kekeh 3, taxi 4, car 4) |
| Board & go | Scheduled shared departures after morning, afternoon, evening and night classes, with seat reservation |
| Trip tracking | Requested → Driver on the way → In progress → Completed, with driver name, vehicle, plate and rating |
| Feedback | Star rating with quick tags; a comment is required for 1–2 star ratings |
| Complaints | Report a problem (optionally linked to a trip), with categories and an urgent flag |
| Drivers | Driver application (licence, expiry, vehicle, plate, supply model), approval status, online switch, earnings, 5% commission owed |
| Coordinator | Admin dashboard with KPIs, driver approval or suspension, and complaint resolution |

## Screens (19)

| # | Screen | File |
|---|---|---|
| 1 | Splash | `lib/screens/onboarding/splash_screen.dart` |
| 2 | Onboarding (3 pages) | `lib/screens/onboarding/onboarding_screen.dart` |
| 3 | Login | `lib/screens/auth/login_screen.dart` |
| 4 | Create account | `lib/screens/auth/register_screen.dart` |
| 5 | Reset password | `lib/screens/auth/forgot_password_screen.dart` |
| 6 | Home (passenger) | `lib/screens/home/home_screen.dart` |
| 7 | Book a ride | `lib/screens/booking/book_ride_screen.dart` |
| 8 | Confirm ride | `lib/screens/booking/confirm_ride_screen.dart` |
| 9 | Trip tracking | `lib/screens/booking/trip_tracking_screen.dart` |
| 10 | Rate trip | `lib/screens/booking/rate_trip_screen.dart` |
| 11 | Trip history | `lib/screens/trips/trip_history_screen.dart` |
| 12 | Trip details | `lib/screens/trips/trip_details_screen.dart` |
| 13 | Board & go departures | `lib/screens/departures/departures_screen.dart` |
| 14 | Report a problem | `lib/screens/support/report_problem_screen.dart` |
| 15 | Profile | `lib/screens/profile/profile_screen.dart` |
| 16 | Edit profile | `lib/screens/profile/edit_profile_screen.dart` |
| 17 | Driver application | `lib/screens/driver/driver_registration_screen.dart` |
| 18 | Driver dashboard | `lib/screens/driver/driver_dashboard_screen.dart` |
| 19 | Coordinator dashboard (3 tabs) | `lib/screens/admin/admin_dashboard_screen.dart` |

`MainShell` (`lib/screens/home/main_shell.dart`) holds the bottom navigation bar for the passenger area: Home, Trips, Departures and Profile.

## Getting started

Requirements: **Flutter 3.35 or newer** (Dart 3.9+), plus Android Studio or VS Code with an Android emulator or phone.

```bash
git clone https://github.com/<your-username>/kampuskar.git
cd kampuskar

# Generate the android/ios/web platform folders (keeps the existing lib/ and test/)
flutter create --org com.kampuskar --project-name kampuskar .

flutter pub get
flutter run
```

### Demo accounts

| Role | Phone | Password |
|---|---|---|
| Passenger | 076 123 456 | kampus123 |
| Driver (approved) | 077 000 111 | driver123 |
| Coordinator / admin | 088 000 999 | admin123 |

You can also tap the **Demo accounts** chips on the login screen. On the Trip tracking screen, the **Simulate next stage (demo)** button moves a trip through its stages.

### Run tests

```bash
flutter analyze
flutter test
```

`test/fare_calculator_test.dart` checks the proposal's figures: SLE 51 / 85 / 124 for a 6 km trip, SLE 4.25 commission on SLE 85, and SLE 28.33 each for a 3-way share. It also checks the form validators. `test/widget_test.dart` checks the splash → onboarding → login flow and the login validation.

## Project structure

```
lib/
├── main.dart                  # App entry, theme, AppScope, router
├── models/                    # Enums (vehicle, trip status, roles, supply models) and data classes
├── services/fare_calculator.dart   # Fare, shared split and 5% commission
├── state/                     # AppState (ChangeNotifier) + AppScope (InheritedNotifier)
├── routes/app_router.dart     # Named routes + typed argument passing
├── data/sample_data.dart      # Pilot campus, pickup points, destinations, drivers, departures
├── theme/app_theme.dart       # Colours, spacing, Material 3 theme
├── utils/                     # Validators and formatters
├── widgets/                   # Reusable widgets (see below)
└── screens/                   # 19 screens grouped by feature
test/                          # Unit and widget tests
docs/screenshots/              # App screenshots
```

### Architecture

- **State management:** `AppState extends ChangeNotifier` holds users, drivers, trips, departures and complaints. `AppScope` (an `InheritedNotifier`) provides it to the widget tree. `AppScope.of(context)` rebuilds a screen when data changes. `AppScope.read(context)` is used inside callbacks. No third-party packages are needed.
- **Navigation:** named routes in `AppRoutes`, built by `AppRouter.onGenerateRoute`, with typed arguments:
  - `BookingRequest` → Confirm ride
  - trip ID (`String`) → Tracking, Rate trip, Trip details, Report a problem
  - `BookingPrefill` → Book ride ("Book again")
  - phone (`String`) → Reset password
  - Edit profile returns `true` to Profile when saved.
  - `pushNamedAndRemoveUntil` clears the back stack after login and logout, and `popUntil` returns to Home after a rating.
- **Backend (planned):** Supabase for authentication, database, storage and real-time ride status. The prototype keeps everything in memory.

### Reusable widgets (`lib/widgets/`)

| Widget | Used for |
|---|---|
| `PrimaryButton` | Every main action: filled / outlined / text variants with a loading spinner |
| `AppTextField` | All text inputs: validation, icons, helper text, password show/hide |
| `AppDropdownField<T>` | Generic validated dropdown: campus, pickup, destination, vehicle, category, supply model |
| `FareBreakdownCard` | Fare explanation on Book, Confirm and Trip details |
| `VehicleOptionCard` | Kekeh / taxi / car selector with live price |
| `TripCard`, `StatusChip` | Trip lists and status labels |
| `TripTimeline` | Trip stage progress |
| `DriverInfoCard` | Driver name, vehicle, plate, rating, call button |
| `DepartureCard` | Board & go seat reservation |
| `RatingBar` | Read-only and interactive star ratings |
| `StatTile`, `InfoRow`, `SectionHeader`, `NoticeBanner`, `EmptyState`, `FormPage`, `KampusKarLogo` | Layout building blocks |
| `showConfirmDialog`, `showSuccessDialog`, `showSnack` | Consistent dialogs and messages |

### Forms and validation (`lib/utils/validators.dart`)

| Form | Checks |
|---|---|
| Login | SL phone format (`076123456` or `+232…`), password required, account and password matched |
| Register | Full name (letters, first + surname), unique phone, optional email format, active campus only, 9-digit student ID, password ≥ 8 with a letter and a number, matching confirmation, terms accepted |
| Reset password | Registered phone, 6-digit code, new password strength |
| Book ride | Pickup and destination required, distance 0.5–60 km, shared passengers 2 to the seat limit, note ≤ 100 characters |
| Rate trip | Star rating required; comment of 10+ characters required for 1–2 stars |
| Report a problem | Trip and category required, description 20–500 characters |
| Edit profile | Name and email rules; emergency contact name and phone must be given together |
| Driver application | Licence number format, expiry date not in the past, vehicle type, plate format (e.g. `AKD 214`), colour, supply model, consent |

## Screenshots

See [`docs/screenshots/`](docs/screenshots/).

| | | |
|---|---|---|
| ![Splash](docs/screenshots/01_splash.png) | ![Onboarding](docs/screenshots/02_onboarding.png) | ![Login](docs/screenshots/03_login.png) |
| ![Register](docs/screenshots/04_register_validation.png) | ![Home](docs/screenshots/06_home.png) | ![Book ride](docs/screenshots/07_book_ride.png) |
| ![Confirm](docs/screenshots/08_confirm_ride.png) | ![Tracking](docs/screenshots/09_trip_tracking.png) | ![Rate](docs/screenshots/10_rate_trip.png) |
| ![History](docs/screenshots/11_trip_history.png) | ![Departures](docs/screenshots/13_departures.png) | ![Driver](docs/screenshots/18_driver_dashboard.png) |

## Roadmap

1. **Prototype:** core screens and flows (this repository)
2. **Limkokwing pilot:** about 40 approved independent drivers, campus pickup points, SMS confirmations, weekly commission settlement
3. **Other Freetown campuses:** FBC, IPAM, COMAHS, MMTU; Orange Money / Afrimoney payments
4. **Wider expansion:** Bo, Kenema, Makeni; vehicle-owner partnerships (25/75) and the KampusKar fleet

## Team: BSEM Group 8

John M.A Koroma · Princess Saio Turay · Zainab M. Jalloh · Mohamed Alpha Dumbuya · Amadu B Bah
