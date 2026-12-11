# GitHub Cloud Mac iOS `.ipa` Builder (Kurd Unity RP v1.5.9)

Because `KurdUnityRP_iOS_Xcode` is **7.9 GB** (bigger than GitHub's 100 MB git push limit and 1 GB free Git LFS limit), this folder pushes **only the GitHub Actions workflow** to git and uploads the Xcode archive chunks to a **GitHub Release** (where up to 2 GB per file is free).

---

## Step 1 — Create GitHub Repo & Push This Folder
1. Create a new GitHub repository (e.g. `kurd-unity-rp-ios`).
2. Open PowerShell in `c:\Users\MaLa\Documents\game\GitHub_iOS_Builder` and push:
   ```powershell
   git init
   git add .
   git commit -m "Add GitHub Actions cloud Mac iOS IPA builder"
   git branch -M main
   git remote add origin https://github.com/<YOUR_USER>/<YOUR_REPO>.git
   git push -u origin main
   ```

---

## Step 2 — Compress & Split `KurdUnityRP_iOS_Xcode` (for GitHub Release)
Run in PowerShell:
```powershell
cd "c:\Users\MaLa\Documents\game\GitHub_iOS_Builder"
powershell -ExecutionPolicy Bypass -File .\prepare_xcode_parts.ps1
```
This compresses `My project\Builds\KurdUnityRP_iOS_Xcode` and splits it into `<1.8 GB` files inside `GitHub_iOS_Builder\release_parts\`:
- `KurdUnityRP_iOS_Xcode.tar.gz.part_00`, `part_01`, ...

*(Alternative: If you prefer hosting a single `KurdUnityRP_iOS_Xcode.tar.gz` on your VPS temporarily instead of GitHub Releases, pass its URL as `xcode_archive_url` when running the workflow.)*

---

## Step 3 — Upload the Parts to a GitHub Release
1. On your GitHub repo page, click **Releases → Draft a new release**.
2. Set **Tag version** = `xcode-v159`.
3. Drag all files from `GitHub_iOS_Builder\release_parts\` into the Release assets box and click **Publish release**.

---

## Step 4 — Build `KurdUnityRP.ipa` in Cloud Mac
1. Open your GitHub repo → **Actions → Build iOS IPA (Cloud Mac) → Run workflow**.
2. Choose:
   - `sign_mode = unsigned` (works with **Sideloadly / AltStore / TrollStore**, no Apple Developer account needed), **OR**
   - `sign_mode = signed` (for **direct Safari OTA / VPS DNS install** — requires setting GitHub Repo Secrets: `APPLE_CERT_P12_BASE64`, `APPLE_CERT_PASSWORD`, `APPLE_PROVISION_BASE64`, `APPLE_TEAM_ID`).
3. Wait ~15–25 minutes for `macos-15` to compile.
4. When finished, go to **Releases → `ipa-v159`** on your repo and download `KurdUnityRP.ipa` (if > 2 GB, download all `KurdUnityRP.ipa.part_*` + `join_ipa_windows.bat` and double-click `join_ipa_windows.bat` on Windows).
5. Put the final `KurdUnityRP.ipa` into `VPS_Server/patches/ios/KurdUnityRP.ipa` on your VPS!
