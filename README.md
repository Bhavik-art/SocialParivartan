# Social Parivartan - Clean India Mobile App

A comprehensive Flutter application aimed at promoting the Clean India (Swachh Bharat) initiative. It empowers citizens and administrators to collaborate, report cleanliness issues, track waste management, and visualize real-time data to create a cleaner environment.

## Features

- **User & Admin Portals:** Dedicated interfaces for citizens and administrators.
- **Authentication:** Secure login and registration powered by Firebase Auth.
- **Issue Reporting:** Users can capture images, apply filters, and upload reports of unclean areas to Firebase Storage and Firestore.
- **Geolocation & Mapping:** Real-time location tracking and map integration using Google Maps and Flutter Map.
- **Analytics & Dashboard:** Interactive charts and data visualization for admins to track progress.
- **Push Notifications:** Real-time updates and notifications using Firebase Cloud Messaging.
- **State Management:** Efficient app state handling using the Provider package.

## Tech Stack

- **Frontend:** Flutter & Dart (SDK ^3.6.0)
- **Backend (BaaS):** Firebase (Authentication, Firestore, Storage, Cloud Functions, Analytics, Messaging)
- **Maps:** Google Maps, Local maps
- **State Management:** Provider
- **Location Services:** Geolocator, Geocoding

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.6.0`)
- Android Studio, VS Code, or IntelliJ with Flutter extensions installed
- A Firebase project configured for your platform (if regenerating configurations)

### Installation

1. Clone the repository or navigate to the project folder:
   ```bash
   cd SocialParivartan
   ```
2. Install all required dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application on your preferred device:
   ```bash
   flutter run
   ```

## Project Structure Highlights

- `lib/main.dart`: Entry point of the application.
- `lib/firebase_options.dart`: Auto-generated Firebase configuration.
- `lib/screens/authe/`: Authentication flow (Login, Signup, etc.).
- `lib/screens/user_screens/`: Interface for citizens to report issues and track history.
- `lib/screens/admin_screens/`: Dashboard for authorities to review reports and view analytics.
- `lib/src/`: Shared widgets, models, constants, and assets (e.g., app logo).

## Key Dependencies
This project relies on robust packages outlined in `pubspec.yaml`, including:
- **Firebase:** `firebase_core`, `cloud_firestore`, `firebase_auth`, `firebase_storage`, `firebase_messaging`
- **Location & Maps:** `google_maps_flutter`, `flutter_map`, `geolocator`, `geocoding`, `latlong2`
- **UI & Visualization:** `fl_chart`, `charts_flutter`, `carousel_slider`, `cached_network_image`
- **Media:** `image_picker`, `file_picker`, `image_filter_pro`
- **Utilities:** `provider`, `shared_preferences`, `permission_handler`, `http`

---
*Developed to contribute towards a greener and cleaner society.*
