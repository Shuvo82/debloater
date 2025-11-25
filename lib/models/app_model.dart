/// Represents the status of an Android app
enum AppStatus {
  enabled,
  disabled,
  unknown,
}

/// Represents the type of an Android app
enum AppType {
  user,
  system,
}

/// Categorizes apps by their purpose/manufacturer
enum AppCategory {
  google('Google', 'Google Services'),
  samsung('Samsung', 'Samsung Apps'),
  social('Social', 'Social Media'),
  system('System', 'System Apps'),
  carrier('Carrier', 'Carrier Bloatware'),
  microsoft('Microsoft', 'Microsoft Apps'),
  facebook('Facebook', 'Facebook/Meta'),
  amazon('Amazon', 'Amazon Services'),
  other('Other', 'Other Apps');

  final String label;
  final String description;

  const AppCategory(this.label, this.description);
}

/// Model representing an Android application
class AppModel {
  final String packageName;
  final String appName;
  final AppStatus status;
  final AppType type;
  final AppCategory category;
  final String? apkPath;
  final bool isSelected;

  const AppModel({
    required this.packageName,
    required this.appName,
    required this.status,
    required this.type,
    required this.category,
    this.apkPath,
    this.isSelected = false,
  });

  /// Check if app is enabled
  bool get isEnabled => status == AppStatus.enabled;

  /// Check if app is disabled
  bool get isDisabled => status == AppStatus.disabled;

  /// Check if app is a system app
  bool get isSystemApp => type == AppType.system;

  /// Check if app is a user app
  bool get isUserApp => type == AppType.user;

  /// Create a copy with modified fields
  AppModel copyWith({
    String? packageName,
    String? appName,
    AppStatus? status,
    AppType? type,
    AppCategory? category,
    String? apkPath,
    bool? isSelected,
  }) {
    return AppModel(
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      status: status ?? this.status,
      type: type ?? this.type,
      category: category ?? this.category,
      apkPath: apkPath ?? this.apkPath,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  /// Create from package name string (e.g., "package:com.example.app")
  factory AppModel.fromPackageLine(String line, {AppType type = AppType.user, bool isDisabled = false}) {
    final packageName = line.replaceFirst('package:', '').trim();
    return AppModel(
      packageName: packageName,
      appName: _getAppNameFromPackage(packageName),
      status: isDisabled ? AppStatus.disabled : AppStatus.enabled,
      type: type,
      category: _categorizePackage(packageName),
    );
  }

  /// Get friendly app name from package name
  static String _getAppNameFromPackage(String packageName) {
    // Common package name mappings
    final mappings = _packageNameMappings;
    if (mappings.containsKey(packageName)) {
      return mappings[packageName]!;
    }

    // Extract app name from package
    final parts = packageName.split('.');
    if (parts.length >= 2) {
      final lastPart = parts.last;
      // Convert camelCase or snake_case to Title Case
      return lastPart
          .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
          .replaceAll('_', ' ')
          .split(' ')
          .map((word) => word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1)}' : '')
          .join(' ');
    }
    return packageName;
  }

  /// Categorize app based on package name
  static AppCategory _categorizePackage(String packageName) {
    final pkg = packageName.toLowerCase();
    
    if (pkg.contains('google') || pkg.startsWith('com.google.')) {
      return AppCategory.google;
    }
    if (pkg.contains('samsung') || pkg.startsWith('com.samsung.') || pkg.startsWith('com.sec.')) {
      return AppCategory.samsung;
    }
    if (pkg.contains('facebook') || pkg.contains('instagram') || pkg.contains('whatsapp') || pkg.startsWith('com.facebook.')) {
      return AppCategory.facebook;
    }
    if (pkg.contains('twitter') || pkg.contains('tiktok') || pkg.contains('snapchat') || pkg.contains('linkedin')) {
      return AppCategory.social;
    }
    if (pkg.contains('microsoft') || pkg.startsWith('com.microsoft.') || pkg.contains('office') || pkg.contains('outlook')) {
      return AppCategory.microsoft;
    }
    if (pkg.contains('amazon') || pkg.startsWith('com.amazon.')) {
      return AppCategory.amazon;
    }
    if (pkg.startsWith('com.android.') || pkg.startsWith('android.') || pkg.contains('systemui')) {
      return AppCategory.system;
    }
    if (pkg.contains('verizon') || pkg.contains('att') || pkg.contains('tmobile') || pkg.contains('sprint') || pkg.contains('carrier')) {
      return AppCategory.carrier;
    }
    
    return AppCategory.other;
  }

  /// Common package name to app name mappings
  static const Map<String, String> _packageNameMappings = {
    // Google Apps
    'com.google.android.gm': 'Gmail',
    'com.google.android.apps.maps': 'Google Maps',
    'com.google.android.youtube': 'YouTube',
    'com.google.android.apps.photos': 'Google Photos',
    'com.google.android.apps.docs': 'Google Docs',
    'com.google.android.apps.messaging': 'Google Messages',
    'com.google.android.dialer': 'Google Phone',
    'com.google.android.contacts': 'Google Contacts',
    'com.google.android.calendar': 'Google Calendar',
    'com.google.android.keep': 'Google Keep',
    'com.google.android.apps.tachyon': 'Google Duo',
    'com.google.android.apps.meetings': 'Google Meet',
    'com.google.android.gms': 'Google Play Services',
    'com.google.android.gsf': 'Google Services Framework',
    'com.google.android.apps.googleassistant': 'Google Assistant',
    'com.google.android.googlequicksearchbox': 'Google Search',
    'com.google.android.music': 'Google Play Music',
    'com.google.android.apps.youtube.music': 'YouTube Music',
    'com.google.android.videos': 'Google Play Movies',
    'com.google.android.apps.books': 'Google Play Books',
    'com.google.android.apps.magazines': 'Google News',
    'com.google.android.apps.fitness': 'Google Fit',
    'com.google.android.apps.walletnfcrel': 'Google Pay',
    'com.google.android.apps.podcasts': 'Google Podcasts',
    'com.google.android.talk': 'Google Hangouts',
    'com.google.android.apps.translate': 'Google Translate',
    'com.google.android.inputmethod.latin': 'Gboard',
    'com.google.android.apps.nbu.files': 'Files by Google',
    'com.google.android.apps.wellbeing': 'Digital Wellbeing',
    'com.google.ar.lens': 'Google Lens',
    
    // Samsung Apps
    'com.samsung.android.messaging': 'Samsung Messages',
    'com.samsung.android.dialer': 'Samsung Phone',
    'com.samsung.android.contacts': 'Samsung Contacts',
    'com.samsung.android.calendar': 'Samsung Calendar',
    'com.samsung.android.email.provider': 'Samsung Email',
    'com.samsung.android.app.notes': 'Samsung Notes',
    'com.samsung.android.voc': 'Samsung Members',
    'com.samsung.android.app.reminder': 'Samsung Reminder',
    'com.samsung.android.themestore': 'Galaxy Themes',
    'com.samsung.android.game.gamehome': 'Game Launcher',
    'com.samsung.android.game.gametools': 'Game Tools',
    'com.samsung.android.bixby.agent': 'Bixby Voice',
    'com.samsung.android.visionintelligence': 'Bixby Vision',
    'com.samsung.android.bixby.service': 'Bixby Service',
    'com.samsung.android.app.spage': 'Bixby Home',
    'com.samsung.android.spay': 'Samsung Pay',
    'com.samsung.android.scloud': 'Samsung Cloud',
    'com.samsung.android.app.galaxyfinder': 'Finder',
    'com.sec.android.app.sbrowser': 'Samsung Internet',
    'com.sec.android.gallery3d': 'Samsung Gallery',
    'com.sec.android.app.camera': 'Samsung Camera',
    'com.sec.android.app.clockpackage': 'Samsung Clock',
    'com.sec.android.app.myfiles': 'My Files',
    'com.sec.android.app.voicenote': 'Voice Recorder',
    'com.samsung.android.smartcallprovider': 'Smart Call',
    
    // Social Media
    'com.facebook.katana': 'Facebook',
    'com.facebook.lite': 'Facebook Lite',
    'com.facebook.orca': 'Messenger',
    'com.instagram.android': 'Instagram',
    'com.whatsapp': 'WhatsApp',
    'com.twitter.android': 'Twitter/X',
    'com.snapchat.android': 'Snapchat',
    'com.zhiliaoapp.musically': 'TikTok',
    'com.linkedin.android': 'LinkedIn',
    'com.pinterest': 'Pinterest',
    'com.reddit.frontpage': 'Reddit',
    'org.telegram.messenger': 'Telegram',
    'com.discord': 'Discord',
    
    // Microsoft Apps
    'com.microsoft.office.outlook': 'Microsoft Outlook',
    'com.microsoft.office.word': 'Microsoft Word',
    'com.microsoft.office.excel': 'Microsoft Excel',
    'com.microsoft.office.powerpoint': 'PowerPoint',
    'com.microsoft.teams': 'Microsoft Teams',
    'com.microsoft.skydrive': 'OneDrive',
    'com.microsoft.office.onenote': 'OneNote',
    'com.microsoft.launcher': 'Microsoft Launcher',
    'com.microsoft.emmx': 'Microsoft Edge',
    'com.microsoft.bing': 'Bing',
    
    // Amazon Apps
    'com.amazon.mShop.android.shopping': 'Amazon Shopping',
    'com.amazon.kindle': 'Kindle',
    'com.amazon.mp3': 'Amazon Music',
    'com.amazon.avod.thirdpartyclient': 'Prime Video',
    'com.amazon.alexa.vox': 'Amazon Alexa',
    
    // System Apps
    'com.android.settings': 'Settings',
    'com.android.systemui': 'System UI',
    'com.android.phone': 'Phone',
    'com.android.contacts': 'Contacts',
    'com.android.mms': 'Messages',
    'com.android.calendar': 'Calendar',
    'com.android.calculator2': 'Calculator',
    'com.android.camera': 'Camera',
    'com.android.camera2': 'Camera',
    'com.android.gallery': 'Gallery',
    'com.android.gallery3d': 'Gallery',
    'com.android.deskclock': 'Clock',
    'com.android.chrome': 'Chrome',
    'com.android.vending': 'Play Store',
    'com.android.bluetooth': 'Bluetooth',
    'com.android.nfc': 'NFC Service',
    'com.android.providers.downloads': 'Downloads',
    'com.android.documentsui': 'Files',
  };

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'appName': appName,
      'status': status.name,
      'type': type.name,
      'category': category.name,
      'apkPath': apkPath,
    };
  }

  /// Create from JSON map
  factory AppModel.fromJson(Map<String, dynamic> json) {
    return AppModel(
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      status: AppStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AppStatus.unknown,
      ),
      type: AppType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AppType.user,
      ),
      category: AppCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => AppCategory.other,
      ),
      apkPath: json['apkPath'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppModel && other.packageName == packageName;
  }

  @override
  int get hashCode => packageName.hashCode;

  @override
  String toString() {
    return 'AppModel(packageName: $packageName, appName: $appName, status: $status, type: $type)';
  }
}

