# Savings chart app

Android app that records savings and shows daily, weekly and monthly charts and a box chart.

## Install on a phone

1. In GitHub open Actions, then the latest green run, and download `savings-app-apk`.
2. Unzip it, copy `app-release.apk` to the phone and open it. Allow installing from this source if Android asks.
3. To update, install the newer APK over the old one. Do not uninstall first.

**Uninstalling the app can erase your records.** There is no account, and you should not count on a backup.

## Signing key (do this once)

The key proves that updates come from you. If you lose it, a new version cannot be installed over the old one, and uninstalling erases records.

1. On a computer with Java installed, run:

       keytool -genkeypair -v -keystore savings.jks -keyalg RSA -keysize 2048 -validity 10000 -alias savings

2. Keep two copies of `savings.jks` and its password somewhere safe. Never add the file to this repository.
3. Turn the file into text:
   - Windows PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\savings.jks")) | Set-Content key.txt`
   - Mac or Linux: `base64 < savings.jks > key.txt`
4. In GitHub open Settings, Secrets and variables, Actions, and add:
   - `KEYSTORE_BASE64`: the contents of `key.txt`
   - `KEYSTORE_PASSWORD`: the password you chose
   - `KEY_ALIAS`: `savings`
   - `KEY_PASSWORD`: the same password
5. Delete `key.txt`.
