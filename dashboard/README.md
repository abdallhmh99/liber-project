# Liber | Owner dashboard

The owner dashboard can sign in to Laravel and add books with a cover. The preview remains available before sign-in.

## Run the dashboard

Start the Laravel API with the corrected book model, a library owner account and at least one category. From the dashboard directory, run:

```powershell
flutter pub get
flutter run -d chrome --no-web-resources-cdn --dart-define=DASHBOARD_API_URL=http://127.0.0.1:8000/api
```

1. Open **Add book** and choose **Sign in**. Use your library owner account.
2. Open **Add book** again. Fill out the form and pick a JPG, PNG or WebP cover up to 2 MB.
3. Choose an existing category from the suggestions or enter its ID. The suggestions include categories associated with books in the catalog.
4. Choose **Save book**. The dashboard opens the refreshed book list after Laravel accepts the request.

The Laravel deployment needs to allow the dashboard's browser origin and serve its storage directory for cover links. Add owner authorization to the Laravel book creation route before using it on a shared or public server.

## Read the code

- [main.dart](lib/main.dart) starts the app and sets the theme.
- [DashboardShell](lib/layouts/dashboard_shell.dart) switches screens and opens the book dialog.
- [Screens](lib/screens) hold the pages and dialogs. [Widgets](lib/widgets) hold reusable visual elements.
- [DashboardApi](lib/services/dashboard_api.dart) sends the sign-in, catalog and cover upload requests.
- [Theme](lib/theme/app_theme.dart) defines colors and typography.

## Checks

```powershell
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

Serve the compiled files in `build/web` over HTTP. Fonts and licenses are in [assets/fonts](assets/fonts).

