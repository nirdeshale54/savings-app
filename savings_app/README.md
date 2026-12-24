# Savings chart app

Android app that records savings and shows daily, weekly and monthly charts and a box chart.

## Signing key (do this once)

The key proves that updates come from you. If you lose it, a new version cannot be installed over the old one, and uninstalling erases records.

1. On a computer with Java installed, run:

       keytool -genkeypair -v -keystore savings.jks -keyalg RSA -keysize 2048 -validity 10000 -alias savings

2. Keep two copies of `savings.jks` and its password somewhere safe. Never add the file to this repository.
3. Turn the file into text:
   - Windows PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("savings.jks")) | Set-Content key.txt`
   - Mac or Linux: `base64 < savings.jks > key.txt`
4. In GitHub open Settings, Secrets and variables, Actions, and add:
   - `KEYSTORE_BASE64`: the contents of `key.txt`
   - `KEYSTORE_PASSWORD`: the password you chose
   - `KEY_ALIAS`: `savings`
   - `KEY_PASSWORD`: the same password
5. Delete `key.txt`.
