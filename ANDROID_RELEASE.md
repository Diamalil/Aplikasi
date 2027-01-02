# FeeKu Android Release Signing

FeeKu is distributed directly as an APK. Every client update must be signed with the same permanent release keystore.

## Important

- Never commit `feeku-release.jks` or `key.properties`.
- Keep at least two secure offline backups of the keystore.
- Do not regenerate the keystore for later updates. Losing it prevents updates signed with this key.
- The first release signed with this key is a one-time migration from any previously installed debug-signed APK. Those installations must back up their local database, install the release APK, and restore the database. After that migration, normal updates preserve app data.

## 1. Generate the permanent keystore on Windows

Run in PowerShell (requires JDK/keytool):

```powershell
keytool -genkeypair -v -keystore "$env:USERPROFILE\feeku-release.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias feeku-release
```

Choose and record the keystore password and key password securely. Do not send either password in chat or put them in the repository.

Back up `%USERPROFILE%\feeku-release.jks` to a second secure location.

## 2. Add GitHub Actions Secrets

Open the repository on GitHub:

**Settings → Secrets and variables → Actions → New repository secret**

Create these four repository secrets:

| Secret name | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64 text of `feeku-release.jks` |
| `ANDROID_KEY_ALIAS` | `feeku-release` |
| `ANDROID_KEY_PASSWORD` | Password for the key alias |
| `ANDROID_STORE_PASSWORD` | Keystore password |

Copy a one-line Base64 representation to the clipboard with PowerShell:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\feeku-release.jks")) | Set-Clipboard
```

Paste that value into the `ANDROID_KEYSTORE_BASE64` secret. Do not commit the encoded value either; it is still the private signing key.

## 3. Configure local release builds (optional)

Place a copy of the same keystore at:

```text
android/feeku-release.jks
```

Create `android/key.properties` locally:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=feeku-release
storeFile=feeku-release.jks
```

Both files are ignored by Git. Never share them or commit them.

Build locally:

```powershell
flutter build apk --release --flavor bukukas
```

Output:

```text
build/app/outputs/flutter-apk/app-bukukas-release.apk
```

## 4. Build and distribute a release from GitHub Actions

After all four GitHub Secrets exist:

1. Open **Actions → FeeKu Android Release**.
2. Select **Run workflow** to build a signed APK for testing.
3. Download the `feeku-release-apk` artifact.

For a client-facing release, first increment the version in `pubspec.yaml`, for example from `1.0.0+1` to `1.0.1+2`, commit and push it to `main`. Then create and push a version tag:

```powershell
git tag v1.0.1
git push origin v1.0.1
```

The workflow builds the signed APK and attaches it to a GitHub Release. Share that GitHub Release page with clients.

## 5. Client update process

After the one-time migration to this release key, clients can install each newer APK over the existing FeeKu app. They should not uninstall or clear app data for normal updates. Android preserves the app's private database during a normal in-place update when the package ID and signing certificate remain the same.

Always increase the Android version code (the number after `+` in `pubspec.yaml`) for each release.
