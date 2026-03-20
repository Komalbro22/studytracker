# 🚀 StudyTracker Deployment Guide

Follow these steps to prepare your app for the Google Play Store and enable Google Sign-In.

## 🔑 1. Generate Upload Keystore
To sign your app for the Play Store, you need a keystore file. 

**Run this command in your terminal (inside the `app` folder):**
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```
*Note: Keep the password safe! You will need it for every update.*

### Update `android/key.properties`
Create a file at `android/key.properties` and add:
```properties
storePassword=<your-password>
keyPassword=<your-password>
keyAlias=upload
storeFile=upload-keystore.jks
```

---

## 🌐 2. Google Sign-In Setup

### A. Google Cloud Console
1. Go to [Google Cloud Console](https://console.cloud.google.com/).
2. Create a new project called "StudyTracker".
3. Go to **APIs & Services > Credentials**.
4. Create an **OAuth 2.0 Client ID** for **Android**:
   - **Package Name**: `com.example.app` (Check yours in `android/app/build.gradle`).
   - **SHA-1 Certificate Fingerprint**: 
   ## 🤖 3. GitHub Actions (Automated Android Build)

The project includes a `.github/workflows/android_release.yml` file to build your app automatically when you push code.

### GitHub Secrets to Add:
Go to your GitHub Repo -> Settings -> Secrets and Variables -> Actions -> **New repository secret**:

| Secret Name | Value |
| :--- | :--- |
| `ANDROID_KEYSTORE_BASE64` | Run `[System.Convert]::ToBase64String([System.IO.File]::ReadAllBytes("app/android/app/upload-keystore.jks"))` in PowerShell to get this string. |
| `ANDROID_KEYSTORE_PASSWORD` | The password you set for the keystore (`komalbro`). |
| `ANDROID_KEY_PASSWORD` | The same password (`komalbro`). |
| `ANDROID_KEY_ALIAS` | `upload` |

---

## 🌐 4. Vercel Deployment (Admin Panel)

To host your **Admin Panel** on Vercel:

1.  Connect your GitHub repository to **Vercel**.
2.  Import the project and set the **Root Directory** to `admin`.
3.  Set the **Build Command** to: `flutter build web --release`
4.  Set the **Output Directory** to: `build/web`
5.  Add your Environment Variables (inherited from `AppConstants.dart` if using `--dart-define` or just hardcode if safe, though Secrets are better).

---

## 🔑 5. Final Google Sign-In Setup

1.  **SHA-1 Fingerprint**:
    - Use the one generated locally Or triggered via the GitHub Action log (some CI tools show signing logs).
    - Add this SHA-1 to your **Firebase Project Settings** (under Android app).
    - Download the updated `google-services.json` and replace it in `app/android/app/`.
2.  **Supabase Auth**:
    - In Supabase -> Authentication -> Providers -> **Google**.
    - Enable it and add your **Client ID** and **Client Secret** from the Google Cloud Console.
    - Set the **Authorized Redirect URIs** in Google Cloud Console to the one provided by Supabase.
     - For Debug: Run `cd android && ./gradlew signingReport`.
     - For Release: Get the SHA-1 from the Google Play Console after uploading your first internal build.
5. Create an **OAuth 2.0 Client ID** for **Web** (Supabase needs this):
   - Copy the **Client ID** and **Client Secret**.

### B. Supabase Configuration
1. Go to your **Supabase Dashboard > Authentication > Providers**.
2. Enable **Google**.
3. Paste the **Client ID** and **Client Secret** (from the Web Client ID created above).
4. Add the **Authorized Redirect URI** provided by Supabase back into your Google Cloud Web Client ID settings.

---

## 📱 3. App Configuration
Ensure your `android/app/build.gradle` has the correct `applicationId`:
```gradle
defaultConfig {
    applicationId "com.example.app"
    ...
}
```

---

## ✅ 4. Finalizing
- Run `flutter clean` and `flutter pub get`.
- Test Google Sign-In on a real device if possible.
- Build the App Bundle: `flutter build appbundle`.
