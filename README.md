# JobLink mobile

Flutter client for the JobLink API (`../api`). Separate git repo from the parent `joblink` repo.

## First-time setup

The platform folders (android/, ios/, ...) are not committed yet. Generate them once:

```sh
flutter create . --org mn.joblink --project-name joblink --platforms android,ios
flutter pub get
```

## Run

```sh
flutter run                                              # uses the deployed API
flutter run --dart-define=API_URL=http://10.0.2.2:8000   # local API from the Android emulator
```
