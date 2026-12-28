# WAY/NORTH — Flutter application starter

WAY/NORTH is being created from scratch as a cross-platform Flutter application. This repository contains the first home-screen experience, the supplied compass brand mark, the supplied optimized biblical-avatar library, and GitHub Actions workflows for Android, iOS, Windows, and Web builds.

## Platforms

- Android — release APK artifact
- iOS — unsigned release `.app` artifact (Apple signing is not configured)
- Windows — release desktop bundle ZIP
- Web — release web bundle ZIP

## Local development

Install Flutter on a supported development computer, then run:

```bash
flutter create --platforms=android,ios,web,windows .
flutter pub get
flutter test
flutter run -d chrome
```

For Windows desktop, run the Windows build on a Windows machine with Visual Studio C++ build tools installed:

```bash
flutter build windows --release
```

## GitHub Actions

`.github/workflows/build.yml` runs on pushes and pull requests to `main` or `master`, and can also be started manually from the GitHub Actions tab. It verifies the project, then builds each target on its appropriate GitHub-hosted runner. Download build outputs from the workflow run's **Artifacts** section.

The iOS artifact is unsigned. Installing on a physical iPhone or distributing through TestFlight/App Store requires an Apple Developer account, signing certificates, provisioning profiles, and a later signing workflow.

## Termux workflow (Android phone)

Termux is used here for file management and Git operations. GitHub Actions performs the Flutter compilation; a standard Termux shell is not a supported Flutter build host.

```bash
pkg update -y && pkg upgrade -y
pkg install git unzip -y
mkdir -p ~/projects
cd ~/projects
unzip ~/storage/downloads/WAYNORTH_Home_Experience_Reference_Rebuild.zip
cd WAYNORTH_Home_Experience_Flutter
git init
git add .
git commit -m "Initial WAY/NORTH Flutter app and CI builds"
```

Create an empty **private** repository named `WAYNORTH` on GitHub, then connect and push:

```bash
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/WAYNORTH.git
git push -u origin main
```

Replace `YOUR_GITHUB_USERNAME` with your GitHub username. GitHub may require a personal access token or browser-based authentication when pushing over HTTPS. Do not put tokens in this repository or in chat.

After the push, open the repository's **Actions** tab. The `WAY-NORTH Flutter CI` workflow should start automatically. The first run creates missing native platform scaffolding in the runner, resolves packages, runs tests, and builds all four targets.

## Current scope and verification status

The Windows/desktop home dashboard has been rebuilt around the supplied layered landscape reference: a warm off-white canvas, compact toolbar, broad left information surface with a coral dot-matrix waveform, light and dark lower surfaces, a transparent independently positioned character portrait, overlapping glass information layers, and a curved translucent navigation dome with tap and swipe selection. The existing mobile dashboard has been retained separately.

The bundled avatar catalogue contains 55 named character records. Every catalogue image path was checked against the bundled files. See `docs/WAYNORTH_WINDOWS_VISUAL_SPEC.md` for the design rules and `docs/IMPLEMENTATION_REPORT.md` for the exact scope and verification limitations.

Flutter compilation, automated widget tests, and a real Windows screenshot comparison could not be run in the packaging environment because the Flutter/Dart SDK and Windows desktop toolchain are not installed here. Those checks remain required before visual sign-off.
