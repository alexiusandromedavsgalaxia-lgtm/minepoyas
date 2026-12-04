# Build and export notes

## Project

- Engine: Godot 4.5.1
- Main scene: `res://scenes/main.tscn`
- iOS bundle identifier: `com.alexius.mimepoyas`
- Renderer: Compatibility / OpenGL ES 3

## Validation

The GitHub Actions workflow validates project import, starts the game headlessly, runs `tests/systems_smoke.gd`, exports the iOS Xcode project, and attempts an unsigned Xcode build.

## iOS signing

The export preset contains a clearly marked placeholder Apple Team ID so Godot can generate the Xcode project in unsigned CI builds. It is not a real developer identity and does not sign the app. Installing the app on a physical iPad or distributing it requires replacing the placeholder with the owner's real Apple Developer Team ID and using the appropriate signing certificate and provisioning profile.

No Apple credentials or provisioning profiles are stored in this repository.

## Source package

The workflow creates a `MINEPOYAS-source.zip` artifact containing the complete tracked project source.
