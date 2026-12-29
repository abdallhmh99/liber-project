# Liber | Owner dashboard

This English Flutter Web project demonstrates the interface only. There are no records, models, API calls or local saves. You can type into the fields and inspect menus. Closing a form discards its contents.

## Run the presentation

Open a terminal in the dashboard directory.

```powershell
flutter pub get
flutter run -d chrome --no-web-resources-cdn
```

1. Start at **Dashboard** and open **Add book**. Show all six fields and choose **Cancel**.
2. Choose **View books → Preview details** to show the empty book layout.
3. Open **Categories** and then **Borrow requests → Preview details**. Inspect the status and payment menus. No changes can be saved.
4. Choose **Sign out** and use **Preview dashboard** to return without credentials.

## Read the code

- [main.dart](lib/main.dart) starts the app and sets the theme.
- [DashboardShell](lib/layouts/dashboard_shell.dart) switches screens and opens the book dialog.
- [Screens](lib/screens) hold the pages and dialogs. [Widgets](lib/widgets) hold reusable visual elements.
- [Theme](lib/theme/app_theme.dart) defines colors and typography.

When integration begins, pass display values into the widgets that currently use dashes. Replace the preview buttons with actions on real rows. Connect the disabled buttons in the book, category, request and login forms to callbacks supplied by their parent screens.

## Checks

```powershell
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

Serve the compiled files in `build/web` over HTTP. Fonts and licenses are in [assets/fonts](assets/fonts).

