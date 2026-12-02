# 🛍️ Target Shop - Flutter E-Commerce App 2026

Target Shop is a modern Flutter e-commerce mobile application built with **Clean Architecture** and **BLoC** state management.

The app supports **Arabic & English**, **Dark Mode**, **Light Mode**, Firebase Authentication, Cloud Firestore, Categories, Products, Favorites, Shopping Cart, Profile Management, and Responsive UI.

---

## ✨ Features

- 🔐 Login & Register
- 🏠 Home Screen
- 📂 Product Categories
- 🛍️ Products by Category
- ❤️ Favorites
- 🛒 Shopping Cart
- 👤 Profile Management
- ⚙️ Settings
- 🌙 Dark & Light Theme
- 🌍 Arabic & English Localization
- 🔥 Firebase Authentication
- ☁️ Cloud Firestore
- 🧩 Clean Architecture
- 🚀 BLoC / Cubit State Management
- 📱 Responsive Design

---

## 🛠 Tech Stack

- Flutter
- Dart
- Firebase
- Cloud Firestore
- Firebase Authentication
- BLoC / Cubit
- Clean Architecture
- StreamBuilder
- Localization
- Material Design

---

## 📂 Project Structure

```text
lib/
├── core/
├── features/
├── config/
├── generated/
└── main.dart
```

---

## 📸 Screenshots

<p align="center">
  <img src="assets/readme/screen1.jpg" width="220"/>
  <img src="assets/readme/screen2.jpg" width="220"/>
  <img src="assets/readme/screen3.jpg" width="220"/>
</p>

<p align="center">
  <img src="assets/readme/screen4.jpg" width="220"/>
  <img src="assets/readme/screen5.jpg" width="220"/>
  <img src="assets/readme/screen6.jpg" width="220"/>
</p>

<p align="center">
  <img src="assets/readme/screen7.jpg" width="220"/>
  <img src="assets/readme/screen8.jpg" width="220"/>
  <img src="assets/readme/screen9.jpg" width="220"/>
</p>

<p align="center">
  <img src="assets/readme/screen10.jpg" width="220"/>
  <img src="assets/readme/screen11.jpg" width="220"/>
  <img src="assets/readme/screen12.jpg" width="220"/>
</p>

---

## 🚀 Getting Started

### Clone the repository

```bash
git clone https://github.com/odayramibakroon/targetshop.git
cd targetshop
```

### Install dependencies

```bash
flutter pub get
```

### Run the application

```bash
flutter run
```

---

## 🔥 Firebase Setup

Configure your own Firebase project before running the application.

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Then run:

```bash
flutter pub get
flutter run
```

---

## 🔑 Keywords

Flutter, Flutter E-Commerce, Firebase, Firestore, Flutter Shop, Shopping App, Clean Architecture, BLoC, Cubit, Arabic, English, Dark Mode, Responsive UI.

---

## 👨‍💻 Author

**Oday Rami Bakroon**

GitHub: https://github.com/odayramibakroon

## Product image URLs and administrator access

The product creation form accepts a direct HTTPS image URL (for example, a public JPG, PNG, or WebP image link). It validates the URL and shows a preview before saving. The image is stored as a URL in the product document; no image upload API key is needed for this flow.

New accounts receive the `customer` role automatically. To grant administrator access, update the intended user's `users/{uid}.role` field to `admin` in the Firebase Console. Do not expose an admin role selector in the client app.

## Firestore security rules

This repository includes a baseline `firestore.rules` file and `firebase.json` points Firebase CLI to it. Review it against your live data and test it in the Firebase Emulator before deployment. To deploy only the rules:

```bash
firebase use work-bf433
firebase deploy --only firestore:rules
```

The rules prevent users from granting themselves admin roles and limit product catalog writes to admins. **Important:** checkout currently creates orders from the Flutter client. Client-side price lookups and Firestore rules cannot provide a fully trusted checkout total against a malicious client. For production payments/orders, move order creation and total calculation to a trusted backend (Cloud Functions or your own server) that reads current catalog prices and validates inventory. Do not treat client-submitted `totalPrice` as authoritative.
