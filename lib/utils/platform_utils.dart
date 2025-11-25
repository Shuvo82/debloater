import 'dart:io';

/// Platform detection and ADB path utilities
class PlatformUtils {
  PlatformUtils._();

  /// Check if running on Windows
  static bool get isWindows => Platform.isWindows;

  /// Check if running on macOS
  static bool get isMacOS => Platform.isMacOS;

  /// Check if running on Linux
  static bool get isLinux => Platform.isLinux;

  /// Get the platform name
  static String get platformName {
    if (isWindows) return 'Windows';
    if (isMacOS) return 'macOS';
    if (isLinux) return 'Linux';
    return 'Unknown';
  }

  /// Get ADB executable name
  static String get adbExecutable {
    return isWindows ? 'adb.exe' : 'adb';
  }

  /// Get common ADB installation paths for the current platform
  static List<String> get commonAdbPaths {
    if (isWindows) {
      return [
        r'C:\platform-tools\adb.exe',
        r'C:\Android\platform-tools\adb.exe',
        r'C:\Program Files\Android\platform-tools\adb.exe',
        r'C:\Program Files (x86)\Android\platform-tools\adb.exe',
        '${Platform.environment['LOCALAPPDATA'] ?? ''}/Android/Sdk/platform-tools/adb.exe',
        '${Platform.environment['USERPROFILE'] ?? ''}/AppData/Local/Android/Sdk/platform-tools/adb.exe',
      ];
    } else if (isMacOS) {
      return [
        '/usr/local/bin/adb',
        '/opt/homebrew/bin/adb',
        '${Platform.environment['HOME'] ?? ''}/Library/Android/sdk/platform-tools/adb',
        '${Platform.environment['HOME'] ?? ''}/Android/Sdk/platform-tools/adb',
        '/Applications/Android Studio.app/Contents/jre/bin/adb',
      ];
    } else if (isLinux) {
      return [
        '/usr/bin/adb',
        '/usr/local/bin/adb',
        '${Platform.environment['HOME'] ?? ''}/Android/Sdk/platform-tools/adb',
        '${Platform.environment['HOME'] ?? ''}/android-sdk/platform-tools/adb',
      ];
    }
    return [];
  }

  /// Check if ADB is available in PATH
  static Future<bool> isAdbInPath() async {
    try {
      final result = await Process.run(
        adbExecutable,
        ['version'],
        runInShell: true,
      );
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Find ADB path by checking common locations
  static Future<String?> findAdbPath() async {
    // First check if it's in PATH
    if (await isAdbInPath()) {
      return adbExecutable;
    }

    // Check common installation paths
    for (final path in commonAdbPaths) {
      final file = File(path);
      if (await file.exists()) {
        return path;
      }
    }

    return null;
  }

  /// Get ADB installation instructions for the current platform
  static String get adbInstallInstructions {
    if (isWindows) {
      return '''
### Installing ADB on Windows

**Method 1: Download Platform Tools (Recommended)**
1. Visit: https://developer.android.com/tools/releases/platform-tools
2. Click "Download SDK Platform-Tools for Windows"
3. Extract the ZIP file to C:\\platform-tools
4. Add to PATH:
   - Press Win + X, select "System"
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Under "System variables", find "Path" and click "Edit"
   - Click "New" and add: C:\\platform-tools
   - Click "OK" on all dialogs
5. Open a new Command Prompt and type: adb version

**Method 2: Using Chocolatey**
```
choco install adb
```

**Method 3: Using Scoop**
```
scoop install adb
```
''';
    } else if (isMacOS) {
      return '''
### Installing ADB on macOS

**Method 1: Using Homebrew (Recommended)**
```bash
brew install android-platform-tools
```

**Method 2: Download Platform Tools**
1. Visit: https://developer.android.com/tools/releases/platform-tools
2. Click "Download SDK Platform-Tools for Mac"
3. Extract the ZIP file
4. Move to a permanent location:
   ```bash
   mkdir -p ~/Library/Android/sdk
   mv platform-tools ~/Library/Android/sdk/
   ```
5. Add to PATH (add to ~/.zshrc or ~/.bash_profile):
   ```bash
   export PATH="\$PATH:\$HOME/Library/Android/sdk/platform-tools"
   ```
6. Restart terminal and verify:
   ```bash
   adb version
   ```
''';
    } else {
      return '''
### Installing ADB on Linux

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install android-tools-adb
```

**Fedora:**
```bash
sudo dnf install android-tools
```

**Arch Linux:**
```bash
sudo pacman -S android-tools
```

**Manual Installation:**
1. Visit: https://developer.android.com/tools/releases/platform-tools
2. Download and extract
3. Add to PATH in ~/.bashrc:
   ```bash
   export PATH="\$PATH:\$HOME/android-sdk/platform-tools"
   ```
''';
    }
  }

  /// Get USB debugging enable instructions
  static String get usbDebuggingInstructions => '''
### Enabling USB Debugging on Android

**Step 1: Enable Developer Options**
1. Open Settings on your Android device
2. Scroll down and tap "About Phone" (or "About Device")
3. Find "Build Number" 
4. Tap "Build Number" **7 times** rapidly
5. You'll see a message: "You are now a developer!"

**Step 2: Enable USB Debugging**
1. Go back to Settings
2. Tap "Developer Options" (usually near the bottom)
3. Scroll down to find "USB Debugging"
4. Toggle USB Debugging **ON**
5. Confirm the prompt if asked

**Step 3: Connect Your Device**
1. Connect your Android device to your computer via USB
2. On your phone, you may see a prompt:
   "Allow USB debugging?"
3. Check "Always allow from this computer"
4. Tap "Allow" or "OK"

**Troubleshooting:**
- Make sure you're using a data-capable USB cable (not charge-only)
- Try different USB ports
- Restart ADB server: `adb kill-server && adb start-server`
- Revoke USB debugging authorizations and re-authorize
''';

  /// Get keyboard shortcut modifier key name for current platform
  static String get modifierKeyName {
    return isMacOS ? 'Cmd' : 'Ctrl';
  }

  /// Get file path separator for current platform
  static String get pathSeparator => Platform.pathSeparator;

  /// Get user home directory
  static String get homeDirectory {
    return Platform.environment['HOME'] ?? 
           Platform.environment['USERPROFILE'] ?? 
           '';
  }

  /// Get app data directory path
  static String get appDataPath {
    if (isWindows) {
      return Platform.environment['APPDATA'] ?? '';
    } else if (isMacOS) {
      return '${homeDirectory}/Library/Application Support';
    } else {
      return '${homeDirectory}/.config';
    }
  }
}

