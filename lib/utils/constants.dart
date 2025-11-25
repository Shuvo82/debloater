/// Application-wide constants
class AppConstants {
  AppConstants._();

  /// App Information
  static const String appName = 'Android Debloater';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'A professional tool to manage Android apps via ADB';

  /// Storage Keys
  static const String themeKey = 'theme_mode';
  static const String lastDeviceKey = 'last_device';
  static const String presetsKey = 'presets';
  static const String disabledAppsKey = 'disabled_apps';
  static const String sidebarCollapsedKey = 'sidebar_collapsed';
  static const String logPanelVisibleKey = 'log_panel_visible';

  /// ADB Commands
  static const String adbDevices = 'devices -l';
  static const String adbListUserApps = 'shell pm list packages -3';
  static const String adbListSystemApps = 'shell pm list packages -s';
  static const String adbListDisabledApps = 'shell pm list packages -d';
  static const String adbListAllApps = 'shell pm list packages';
  static const String adbDisableApp = 'shell pm disable-user --user 0';
  static const String adbEnableApp = 'shell pm enable';
  static const String adbGetAppPath = 'shell pm path';
  static const String adbUninstall = 'shell pm uninstall -k --user 0';
  static const String adbVersion = 'version';
  static const String adbStartServer = 'start-server';
  static const String adbKillServer = 'kill-server';

  /// Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  static const Duration staggerDelay = Duration(milliseconds: 50);

  /// Debounce Durations
  static const Duration searchDebounce = Duration(milliseconds: 300);
  static const Duration refreshDebounce = Duration(milliseconds: 1000);

  /// Auto-refresh intervals
  static const Duration deviceRefreshInterval = Duration(seconds: 5);
  static const Duration appRefreshInterval = Duration(seconds: 30);

  /// UI Constants
  static const double borderRadius = 10.0;
  static const double cardElevation = 0.0;
  static const double iconSize = 24.0;
  static const double smallIconSize = 18.0;
  static const double largeIconSize = 32.0;

  /// Max items for performance
  static const int maxLogEntries = 500;
  static const int maxSearchHistory = 10;

  /// Safe to disable preset packages
  static const List<String> safeToDisablePackages = [
    // Google Bloatware
    'com.google.android.apps.tachyon',
    'com.google.android.apps.magazines',
    'com.google.android.videos',
    'com.google.android.music',
    'com.google.android.apps.books',
    'com.google.android.apps.podcasts',
    'com.google.android.apps.wellbeing',
    'com.google.android.feedback',
    'com.google.android.printservice.recommendation',
    'com.google.android.gm.exchange',
    'com.google.android.apps.docs.editors.docs',
    'com.google.android.apps.docs.editors.sheets',
    'com.google.android.apps.docs.editors.slides',
    'com.google.android.youtube.music',
    'com.google.ar.lens',
    
    // Samsung Bloatware
    'com.samsung.android.game.gamehome',
    'com.samsung.android.game.gametools',
    'com.samsung.android.app.spage',
    'com.samsung.android.bixby.agent',
    'com.samsung.android.bixby.service',
    'com.samsung.android.visionintelligence',
    'com.samsung.android.app.routines',
    'com.samsung.android.arzone',
    'com.samsung.android.aremoji',
    'com.samsung.android.ardrawing',
    'com.samsung.android.app.tips',
    'com.samsung.android.mobileservice',
    'com.samsung.android.themestore',
    'com.samsung.android.app.dressroom',
    'com.samsung.android.voc',
    'com.samsung.android.scloud',
    'com.samsung.android.app.sharelive',
    'com.samsung.storyservice',
    
    // Facebook Suite
    'com.facebook.katana',
    'com.facebook.orca',
    'com.facebook.system',
    'com.facebook.appmanager',
    'com.facebook.services',
    
    // Microsoft Bloatware
    'com.microsoft.skydrive',
    'com.microsoft.appmanager',
    'com.microsoft.office.officehubrow',
    
    // Amazon Bloatware
    'com.amazon.mShop.android.shopping',
    'com.amazon.appmanager',
    
    // Common Carrier Bloatware
    'com.asurion.android.protech.att',
    'com.att.android.attsmartwifi',
    'com.att.tv',
    'com.mobitv.client.tmobiletvhd',
    'com.sprint.ce.apncontrol',
  ];

  /// Critical system packages that should never be disabled
  static const List<String> criticalSystemPackages = [
    'com.android.systemui',
    'com.android.settings',
    'com.android.phone',
    'com.android.providers.settings',
    'com.android.providers.contacts',
    'com.android.providers.telephony',
    'com.android.providers.media',
    'com.android.providers.downloads',
    'com.android.launcher',
    'com.android.launcher3',
    'com.android.inputmethod',
    'com.android.keyguard',
    'com.google.android.gms',
    'com.google.android.gsf',
    'com.android.vending',
    'com.android.packageinstaller',
    'com.android.permissioncontroller',
  ];

  /// Check if package is safe to disable
  static bool isSafeToDisable(String packageName) {
    return safeToDisablePackages.contains(packageName);
  }

  /// Check if package is critical
  static bool isCriticalPackage(String packageName) {
    return criticalSystemPackages.any(
      (critical) => packageName.startsWith(critical) || packageName == critical,
    );
  }
}

