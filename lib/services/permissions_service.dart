import 'package:permission_handler/permission_handler.dart';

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
  final Permission permission;
}

class PermissionsService {
  PermissionsService._();

  static final PermissionsService instance = PermissionsService._();

  static final List<PermissionItem> items = [
    const PermissionItem(
      id: 'notification',
      nameAr: 'الإشعارات',
      nameEn: 'Notifications',
      permission: Permission.notification,
    ),
    const PermissionItem(
      id: 'exact_alarm',
      nameAr: 'المنبهات الدقيقة',
      nameEn: 'Exact alarms',
      permission: Permission.scheduleExactAlarm,
    ),
    const PermissionItem(
      id: 'battery',
      nameAr: 'تجاهل تحسين البطارية',
      nameEn: 'Ignore battery optimization',
      permission: Permission.ignoreBatteryOptimizations,
    ),
    const PermissionItem(
      id: 'overlay',
      nameAr: 'الظهور فوق التطبيقات',
      nameEn: 'Display over other apps',
      permission: Permission.systemAlertWindow,
    ),
    const PermissionItem(
      id: 'storage',
      nameAr: 'التخزين',
      nameEn: 'Storage',
      permission: Permission.storage,
    ),
    const PermissionItem(
      id: 'audio',
      nameAr: 'ملفات الصوت',
      nameEn: 'Audio files',
      permission: Permission.audio,
    ),
    const PermissionItem(
      id: 'location',
      nameAr: 'الموقع',
      nameEn: 'Location',
      permission: Permission.location,
    ),
    const PermissionItem(
      id: 'camera',
      nameAr: 'الكاميرا',
      nameEn: 'Camera',
      permission: Permission.camera,
    ),
    const PermissionItem(
      id: 'microphone',
      nameAr: 'المايك',
      nameEn: 'Microphone',
      permission: Permission.microphone,
    ),
    const PermissionItem(
      id: 'phone',
      nameAr: 'الهاتف',
      nameEn: 'Phone',
      permission: Permission.phone,
    ),
    const PermissionItem(
      id: 'contacts',
      nameAr: 'جهات الاتصال',
      nameEn: 'Contacts',
      permission: Permission.contacts,
    ),
  ];

  Future<bool> isGranted(PermissionItem item) async {
    return item.permission.isGranted;
  }

  Future<bool> request(PermissionItem item) async {
    final PermissionStatus status = await item.permission.request();
    return status.isGranted;
  }

  Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
