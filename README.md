# iOS 6 Recreation

A SwiftUI app that recreates the iOS 6 look: slide to unlock, glossy icons, the glass dock,
the zoom-open animation, and working Notes, Calculator, Clock, Calendar and Settings apps.

Note: like any iPhone app, it runs inside its own window. It can't change your real Home Screen.

## How to use it on your iPhone
- **Home button** (on the black strip at the bottom): tap it to go home.
- **Press and hold** the Home button to lock.
- Change the wallpaper in Settings → Brightness & Wallpaper.

---

## Build the .ipa (no Mac needed)

GitHub's free Mac build machines compile the app for you.

1. Make a free account at **github.com**.
2. Click **+** (top right) → **New repository**. Name it `iOS6Recreation`, choose **Public**,
   and click **Create repository**.
   (Public repos get unlimited free Mac build minutes.)
3. On the new repo page, click **uploading an existing file**.
4. Unzip `iOS6Recreation.zip` on your PC. Open the `iOS6Recreation` folder, select **everything inside it**
   (including the `.github` folder), and drag it all onto the GitHub upload page.
   Click **Commit changes**.
5. Click the **Actions** tab. A build called **Build IPA** starts on its own and takes about 5–10 minutes.
   If it doesn't start, click **Build IPA** → **Run workflow**.
6. When it shows a green check, click the build and scroll down to **Artifacts**. Download **iOS6-ipa**.
   It downloads as a zip; unzip it to get `iOS6.ipa`.

If the build fails with a red X, click it, open the failed step, and copy the error text.
It can be fixed.

## Install with Sideloadly (Windows)

1. Install **iTunes** and **iCloud** from Apple's website (the versions from apple.com, not the
   Microsoft Store), then install **Sideloadly** from sideloadly.io.
2. Plug your iPhone into the PC with a cable and tap **Trust** on the phone.
3. Drag `iOS6.ipa` into Sideloadly, type your Apple ID email, and click **Start**.
   It asks for your Apple ID password in its own window.
4. On the iPhone:
   - Settings → General → **VPN & Device Management** → tap your Apple ID → **Trust**.
   - If asked, turn on Settings → Privacy & Security → **Developer Mode** and restart.
5. Open **iOS 6** from your Home Screen.

With a free Apple ID, the app stops opening after **7 days**. Run Sideloadly again with the same
`.ipa` to refresh it.
