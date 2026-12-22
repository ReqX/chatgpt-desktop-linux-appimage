# ChatGPT Desktop for Linux (AppImage)

Unofficial x86-64 AppImage packaging of OpenAI’s Linux desktop app, including Codex. It repackages the official download without changing the app binaries. No DEB/RPM installation, OS layering, or development container is needed on the target machine. This project is not affiliated with OpenAI.

## Why this exists

OpenAI ships the Linux desktop app as DEB and RPM packages. On immutable desktops like Bazzite, an AppImage lets us use ChatGPT and Codex without layering packages onto the system or running a separate container.

**A note to OpenAI:** Thanks for bringing the desktop app to Linux. We’d prefer to install it directly from you. An official AppImage or Flatpak would make this project unnecessary, which is exactly the outcome we’d like.

## Install and update

Download `ChatGPT-Desktop-x86_64.AppImage` from [Releases](https://github.com/ReqX/chatgpt-desktop-linux-appimage/releases/latest). In [Gear Lever](https://github.com/mijorus/gearlever), open the AppImage and select **Move to app menu**. Leave its update source at **Default** so Gear Lever uses the information embedded in the AppImage. Updates replace the AppImage, not your app data. Gear Lever downloads the full AppImage; the `.zsync` file provides update metadata.

To verify the download, place the `.sha256` file next to the AppImage and run `sha256sum -c ChatGPT-Desktop-x86_64.AppImage.sha256`.

The [build workflow](.github/workflows/build.yml) and the provenance file attached to each release document the packaging process and the source package used.
