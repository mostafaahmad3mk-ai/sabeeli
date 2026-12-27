import 'package:permission_handler/permission_handler.dart' as ph;

class PermissionItem {
  const PermissionItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.permission,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final ph.Permission permission;
}

class PermissionsService {
  PermissionsService._();

  static final PermissionsService instance = PermissionsService._();

  static final List<PermissionItem> items = [
    PermissionItem(
      id: 'notification',
      nameAr: 'الإشعارات',
      nameEn: 'Notifications',
      permission: ph.Permission.notification,
    ),
    PermissionItem(
      id: 'exact_alarm',
      nameAr: 'المنبهات الدقيقة',
      nameEn: 'Exact alarms',
      permission: ph.Permission.scheduleExactAlarm,
    ),
    PermissionItem(
      id: 'battery',
      nameAr: 'تجاهل تحسين البطارية',
      nameEn: 'Ignore battery optimization',
      permission: ph.Permission.ignoreBatteryOptimizations,
    ),
    PermissionItem(
      id: 'overlay',
      nameAr: 'الظهور فوق التطبيقات',
      nameEn: 'Display over other apps',
      permission: ph.Permission.systemAlertWindow,
    ),
    PermissionItem(
      id: 'storage',
      nameAr: 'التخزين',
      nameEn: 'Storage',
      permission: ph.Permission.storage,
    ),
    PermissionItem(
      id: 'audio',
      nameAr: 'ملفات الصوت',
      nameEn: 'Audio files',
      permission: ph.Permission.audio,
    ),
    PermissionItem(
      id: 'location',
      nameAr: 'الموقع',
      nameEn: 'Location',
      permission: ph.Permission.location,
    ),
    PermissionItem(
      id: 'camera',
      nameAr: 'الكاميرا',
      nameEn: 'Camera',
      permission: ph.Permission.camera,
    ),
    PermissionItem(
      id: 'microphone',
      nameAr: 'المايك',
      nameEn: 'Microphone',
      permission: ph.Permission.microphone,
    ),
    PermissionItem(
      id: 'phone',
      nameAr: 'الهاتف',
      nameEn: 'Phone',
      permission: ph.Permission.phone,
    ),
    PermissionItem(
      id: 'contacts',
      nameAr: 'جهات الاتصال',
      nameEn: 'Contacts',
      permission: ph.Permission.contacts,
    ),
  ];

  Future<bool> isGranted(PermissionItem item) async {
    return item.permission.isGranted;
  }

  Future<bool> request(PermissionItem item) async {
    final ph.PermissionStatus status = await item.permission.request();
    return status.isGranted;
  }

  Future<void> openSystemSettings() async {
    await ph.openAppSettings();
  }
}
