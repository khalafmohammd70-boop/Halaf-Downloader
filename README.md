# Halaf Downloader

A SwiftUI starter project for iPhone, with Arabic/English UI, direct-file downloads, a local media library, file import, and playback.

## Important scope
- Downloads are limited to direct HTTP/HTTPS file URLs that the user is authorized to download.
- This app does not extract or rip media from YouTube. Use YouTube's permitted offline/download features or creator-provided download links.
- The starter download implementation uses `URLSession` and is intended for ordinary downloadable files. It does not yet provide background-resume, segmented downloads, or guaranteed progress reporting.

## Open in Xcode
1. On a Mac with a current version of Xcode, create a new **iOS App** project named `HalafDownloader`.
2. Choose **SwiftUI** and **Swift**.
3. Replace the generated Swift files with the files in `HalafDownloader/`.
4. Set the deployment target to iOS 16 or later.
5. Choose your own signing Team under **Signing & Capabilities**, then build and run on an iPhone or simulator.

## Current features
- Arabic and English language toggle
- Right-to-left layout for Arabic
- Direct URL download to the app's Documents directory
- Import compatible media from the iPhone Files picker
- Local media library with delete and playback
- Dark navy/blue interface

## Next development steps
- Add a real download queue with background URLSession support
- Persist the library index across app launches
- Add file type/size validation and storage management
- Add app icon and launch screen
- Test on physical iPhone devices


## GitHub cloud build (no Mac required locally)
This repository includes a GitHub Actions workflow and an XcodeGen project definition.
1. Upload all project files to a GitHub repository (keep the `.github` folder and `project.yml`).
2. Open the repository's **Actions** tab.
3. Select **Build Halaf Downloader**, then **Run workflow** (or push to `main`/`master`).
4. When the run finishes, open its summary and download the `HalafDownloader-iOS-Simulator` artifact.

**Important:** this workflow produces an iOS Simulator `.app` package for build verification. It is NOT an installable iPhone IPA. A signed device IPA requires Apple code-signing assets (a distribution/development certificate and provisioning profile) and a separate export workflow. This cloud build also does not publish the app to the App Store.
