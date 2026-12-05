# GitHub Setup Guide - Restaurant POS & KDS

This guide walks you through the **one-time setup** to get automatic builds, releases, and OTA updates working.

---

## 📋 Prerequisites (Do Once)

### 1. Install Git
- Download: https://git-scm.com/download/win
- Install with default settings
- Restart terminal after install

### 2. Create GitHub Personal Access Token (PAT)
1. Go to: https://github.com/settings/tokens
2. Click **"Generate new token (classic)"**
3. Name: `POS Auto Build`
4. Expiration: `No expiration` (or 1 year)
5. **Scopes** - Check these:
   - ✅ `repo` (Full control of private repositories)
   - ✅ `workflow` (Update GitHub Action workflows)
   - ✅ `delete_repo` (For cleanup of old releases)
6. Click **"Generate token"**
7. **COPY THE TOKEN** - you won't see it again!

### 3. Verify Repository Access
- Ensure you have **write access** to: https://github.com/papayasds-ai/POS
- The repo should be **public** (for free GitHub Actions minutes)

---

## 🚀 One-Time Setup (Run Once)

### Option A: Automated Script (Easiest)
```cmd
cd C:\Users\Hamza\Downloads\POS
PUSH_TO_GITHUB.bat
```
- When prompted for password, **paste your PAT** (not GitHub password)

### Option B: Manual Commands
```cmd
cd C:\Users\Hamza\Downloads\POS
git init
git remote add origin https://github.com/papayasds-ai/POS.git
git config user.name "Your Name"
git config user.email "your@email.com"
git add -A
git commit -m "chore: initial commit - Restaurant POS & KDS"
git push -u origin main
```
- When prompted for password, **paste your PAT**

---

## ✅ Verify Setup Worked

1. Go to: https://github.com/papayasds-ai/POS
2. Click **Actions** tab
3. You should see: **"Build & Release POS/KDS"** workflow
4. It should be **running** (yellow) or **completed** (green/red)

---

## 📦 Creating Releases (Whenever You Want New Version)

### Method 1: Automated Script
```cmd
cd C:\Users\Hamza\Downloads\POS
CREATE_RELEASE.bat
```
- Enter version like: `v1.1.0` or `v2.0.0-beta.1`

### Method 2: Manual Git Tag
```cmd
git tag -a v1.1.0 -m "Release v1.1.0 - Added new menu items"
git push origin v1.1.0
```

### Method 3: GitHub Web UI
1. Go to: https://github.com/papayasds-ai/POS/releases
2. Click **"Create a new release"**
3. Tag: `v1.1.0` (create new)
4. Title: `Release v1.1.0`
5. Description: Add changelog
6. Click **"Publish release"**

---

## 🔄 What Happens Automatically

When you push a tag (v*), GitHub Actions:

| Step | Time | Description |
|------|------|-------------|
| 1. Build Windows | ~3 min | Compiles native `.exe` with launcher scripts |
| 2. Build Android | ~5 min | Creates 3 APKs (arm64, armv7, x86_64) |
| 3. Create Release | ~1 min | Publishes to GitHub Releases with all assets |
| 4. Update OTA Manifest | ~30 sec | Updates `ota-manifest` branch with new URLs |
| 5. Cleanup Old Releases | ~30 sec | Deletes releases older than latest 5 |

**Total: ~10 minutes**

---

## 📱 OTA Updates (Automatic for Users)

### How It Works
1. App checks `https://raw.githubusercontent.com/papayasds-ai/POS/ota-manifest/ota_manifest.json` on startup
2. Compares current version with manifest version
3. If newer version exists:
   - **Mandatory**: Forces update screen (user must update)
   - **Optional**: Shows banner with "Update" button

### Manifest Structure (auto-generated)
```json
{
  "version": "v1.1.0",
  "published_at": "2024-12-05T15:30:00Z",
  "platforms": {
    "windows": {
      "url": "https://github.com/.../restaurant_pos_kds.exe",
      "filename": "restaurant_pos_kds.exe",
      "launchers": ["launch_pos.bat", "launch_kds.bat"]
    },
    "android": {
      "arm64_v8a": { "url": "...", "filename": "pos-arm64-v8a.apk", "min_api": 21 },
      "armeabi_v7a": { "url": "...", "filename": "pos-armeabi-v7a.apk", "min_api": 21 },
      "x86_64": { "url": "...", "filename": "pos-x86_64.apk", "min_api": 21 }
    }
  },
  "changelog": "- Added new feature\n- Fixed bug",
  "mandatory": false
}
```

---

## 🗑️ Automatic Cleanup

### Old Releases (GitHub Releases Page)
- **Keeps**: Latest 5 releases
- **Deletes**: Older releases + their assets + git tags
- **Preserves**: `ota-manifest` branch (always kept)

### Old Workflow Runs (Actions Tab)
- **Keeps**: Latest 10 runs
- **Deletes**: Runs older than 30 days

---

## 🛠️ Customization

### Change Release Retention
Edit `.github/workflows/build-and-release.yml`:
```yaml
# Line ~280: Keep latest 10 instead of 5
keep_latest: 10
```

### Change OTA Check Interval
Edit `lib/main.dart`:
```dart
// Line ~60: Check every 1 hour instead of 4
checkInterval: const Duration(hours: 1),
```

### Add Slack/Discord Notifications
Add to workflow (after `notify` job):
```yaml
- name: Notify Slack
  uses: 8398a7/action-slack@v3
  with:
    status: ${{ job.status }}
    channel: '#releases'
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

---

## 🔐 Security Notes

| Secret | Purpose | Who Can Access |
|--------|---------|----------------|
| `GITHUB_TOKEN` | Built-in, auto-provided | Workflow only |
| Your PAT | Push code, create releases | You only |
| Release assets | Public downloads | Anyone |

**Never commit PATs to the repo!**

---

## 📞 Troubleshooting

| Issue | Solution |
|-------|----------|
| "Permission denied" on push | Use PAT as password, not GitHub password |
| Workflow fails at "Build Windows" | Check Actions logs - usually missing dependencies |
| Android build fails | Ensure `flutter build apk` works locally first |
| OTA not working | Verify `ota-manifest` branch exists and has `ota_manifest.json` |
| Release not created | Tag must start with `v` (e.g., `v1.0.0`, not `1.0.0`) |

---

## 🎯 Quick Commands Reference

```cmd
# Push code changes (no new release)
git add -A
git commit -m "feat: add new feature"
git push

# Create release (triggers full build)
CREATE_RELEASE.bat

# Check workflow status
# Open: https://github.com/papayasds-ai/POS/actions

# View OTA manifest
# Open: https://raw.githubusercontent.com/papayasds-ai/POS/ota-manifest/ota_manifest.json

# Download latest release manually
# Open: https://github.com/papayasds-ai/POS/releases/latest
```

---

## ✅ You're Ready!

After running `PUSH_TO_GITHUB.bat` once, **every future release is just:**

```cmd
CREATE_RELEASE.bat
# Enter version (e.g., v1.1.0)
# Done! GitHub does the rest.
```

Your users get native Windows EXE + Android APKs with automatic OTA updates. 🚀