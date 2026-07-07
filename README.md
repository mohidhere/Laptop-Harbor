# 💻 Laptop Harbor

A modern Flutter-based e-commerce application built with Flutter,
Firebase, and Cloudinary. The application provides separate User and
Admin experiences, allowing customers to browse and purchase laptops
while administrators manage products efficiently.

------------------------------------------------------------------------

# ✨ Features

## 👤 User Features

-   Firebase Authentication (Login, Signup, Forgot Password)
-   Browse Laptop Products
-   Search Products
-   Wishlist
-   Shopping Cart
-   Product Reviews
-   Responsive UI
-   Secure Authentication

## 👨‍💼 Admin Features

-   Admin Dashboard
-   Add Products
-   Edit Products
-   Delete Products
-   Upload Product Images with Cloudinary
-   Manage Product Catalog

------------------------------------------------------------------------

# 🛠 Tech Stack

-   Flutter
-   Dart
-   Firebase Core
-   Firebase Authentication
-   Cloud Firestore
-   Cloudinary
-   Provider
-   Shared Preferences

------------------------------------------------------------------------

# 📂 Project Structure

``` text
lib/
├── firebase_options.dart
├── main.dart
├── models/
│   └── entities.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── admin/
│   │   └── admin_shell.dart
│   ├── authentication/
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   └── forgot_password_screen.dart
│   └── user/
│       └── user_shell.dart
├── services/
│   ├── auth/
│   │   └── auth_service.dart
│   ├── cloudinary/
│   │   └── cloudinary_service.dart
│   └── firestore/
│       └── firestore_service.dart
└── widgets/
    └── premium_widgets.dart
```

# 🚀 Getting Started

1.  Clone the repository.
2.  Run `flutter pub get`
3.  Create a Firebase project.
4.  Add `google-services.json` to `android/app/`
5.  (Optional) Add `GoogleService-Info.plist` to `ios/Runner/`
6.  Run `flutterfire configure`
7.  Run `flutter run`

# 🤝 Contributors

Developed collaboratively by: - Muhammad Mohid - Teammate

AI-powered tools such as Codex and AntiGravity IDE were used to assist
with implementation, debugging, and improving development productivity.
The design, architecture, integration, and testing were completed by the
development team.

# 📌 Future Improvements

-   Online Payments
-   Order Tracking
-   Push Notifications
-   Product Comparison
-   Dark Mode
-   User Profile Management
-   Analytics Dashboard

# 📄 License

This project is intended for educational and portfolio purposes.
