# Build and export notes

## Project

- Engine: Godot 4.5.1
- Main scene: `res://scenes/main.tscn`
- iOS bundle identifier: `com.alexius.mimepoyas`
- Renderer: Compatibility / OpenGL ES 3

## Validation

The GitHub Actions workflow validates project import, starts the game headlessly, runs `tests/systems_smoke.gd`, exports the iOS Xcode project, and attempts an unsigned Xcode build.

## iOS signing

The repository intentionally does not contain an Apple Developer Team ID, signing certificate, or provisioning profile. The CI build is unsigned. Installing an app on a physical iPad or distributing it requires signing with the owner's own Apple Developer credentials and provisioning profile.

## Source package

The workflow creates a `MINEPOYAS-source.zip` artifact containing the complete tracked project source.