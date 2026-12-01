# KOPI-BOY_MOBILE

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Manual roles

The app assigns roles using the email allowlist in `lib/auth_service.dart`,
not Firebase custom claims. The current admin email is `Rizqi@gmail.com`;
other emails are treated as customers. To add or remove admins, edit that
allowlist and rebuild the app.

Firebase is still used to authenticate email and password. This client-side
allowlist only controls app access and is not suitable for protecting
server-side data or APIs.
