SILABAT - Flutter + Firebase (Minimal scaffold)
-----------------------------------------------
This is a minimal scaffold of a Flutter app (SILABAT) with Firebase integration
and admin login + 3 CRUD pages (Lapangan, Reservasi, Turnamen).

IMPORTANT:
- This is a scaffold, not a full generated Flutter project with Android/iOS folders.
- To use, create a new Flutter project (`flutter create silabat_app`)
  then replace the `lib/` folder contents with the files here.
- Run `flutter pub add firebase_core firebase_auth cloud_firestore`
- Use `flutterfire configure` to generate `lib/firebase_options.dart` or
  replace the placeholder with your own Firebase config.

Steps to run:
1. Create a new Flutter project:
   flutter create silabat_app
2. Copy the contents of this scaffold into silabat_app/lib/
3. Add dependencies:
   flutter pub add firebase_core firebase_auth cloud_firestore
4. Configure Firebase (flutterfire CLI recommended):
   dart pub global activate flutterfire_cli
   flutterfire configure
5. Run the app:
   flutter run
