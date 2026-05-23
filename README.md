# Smart Agricultural Robot - Flutter App

## Automatic APK Build via GitHub Actions

This repository is configured to automatically build your APK every time you push changes.

### How to Get Your APK (No Local Setup Needed!)

1. **Push any change** to this repository
2. Go to **Actions** tab on GitHub
3. Wait 3-5 minutes for build to complete
4. Download the APK from the **Artifacts** section

### Manual Build Trigger

You can also manually trigger a build:
1. Go to **Actions** tab
2. Click **Build Flutter APK**
3. Click **Run workflow**

### Important: Add Alert Sound

The file `assets/sounds/alert.mp3` is a placeholder. You MUST replace it with a real MP3 audio file before the app will work correctly. The app will crash when trying to play the alert sound if this is not a valid audio file.

### TCP Data Format for Robot

Your Raspberry Pi should send data in these formats:
- Battery: `BATT|85`
- Alert: `ALERT|Leaf Blight|0.92|iVBORw0KGgoAAAANSUhEUg...` (base64 image)

### Configuration

- Robot IP: 192.168.4.1
- Robot Port: 5000
- Commands are customizable in the Settings screen
