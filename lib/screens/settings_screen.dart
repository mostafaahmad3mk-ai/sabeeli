import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/focus_service.dart';
import '../services/permissions_service.dart';
import '../services/prayer_service.dart';
import '../services/vault_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.isArabic});

  final bool isArabic;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PrayerService _prayer = PrayerService.instance;
  final FocusService _focus = FocusService.instance;
  final PermissionsService _permissions = PermissionsService.instance;
  final VaultService _vault = VaultService.instance;

  final Map<String, bool> _granted = {};

  String _t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    for (final PermissionItem item in PermissionsService.items) {
      _granted[item.id] = await _permissions.isGranted(item);
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _askPermission(PermissionItem item) async {
    final bool ok = await _permissions.request(item);
    if (!mounted) return;
    setState(() => _granted[item.id] = ok);
  }

  Future<String?> _askText(String title, {bool secret = false}) async {
    final TextEditingController controller = TextEditingController();

    final String? result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(title),
          content: TextField(
            controller: controller,
            obscureText: secret,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_t('إلغاء', 'Cancel')),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              child: Text(_t('حفظ', 'Save')),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _startFocus(int minutes) async {
    if (!await _focus.hasPassword()) {
      final String? pass = await _askText(
        _t('اختر كلمة سر القفل', 'Choose a lock password'),
        secret: true,
      );
      if (pass == null || pass.isEmpty) return;
      await _focus.setPassword(pass);
    }
    await _focus.start(Duration(minutes: minutes));
    if (!mounted) return;
    setState(() {});
    _message(_t('بدأ وضع التركيز', 'Focus mode started'));
  }

  Future<void> _stopFocus() async {
    final String? pass = await _askText(
      _t('كلمة سر القفل', 'Lock password'),
      secret: true,
    );
    if (pass == null) return;
    final bool ok = await _focus.unlockWithPassword(pass);
    if (!mounted) return;
    setState(() {});
    _message(
      ok ? _t('تم فتح القفل', 'Unlocked') : _t('كلمة سر غلط', 'Wrong password'),
    );
  }

  Future<void> _openVault() async {
    final String? pass = await _askText(
      _t('كلمة السر الرئيسية', 'Master password'),
      secret: true,
    );
    if (pass == null || pass.isEmpty) return;

    if (!await _vault.exists()) {
      await _vault.save(password: pass, plainText: '');
      final String key = _vault.generateRecoveryKey();
      if (!mounted) return;
      _message('${_t('مفتاح الاسترجاع', 'Recovery key')}: $key');
      return;
    }

    final String? content = await _vault.open(pass);
    if (!mounted) return;
    _message(
      content == null
          ? _t('كلمة سر غلط', 'Wrong password')
          : _t('تم فتح الخزنة', 'Vault opened'),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.green,
        ),
      ),
    );
  }

  Widget _prayerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(_t('مواعيد الصلاة', 'Prayer times')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButton<String>(
            isExpanded: true,
            value: _prayer.methodId,
            items: [
              for (final PrayerMethodOption option in PrayerService.methods)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(widget.isArabic ? option.nameAr : option.nameEn),
                ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() => _prayer.methodId = value);
            },
          ),
        ),
        SwitchListTile(
          title: Text(_t('العصر بالمذهب الحنفي', 'Hanafi Asr')),
          value: _prayer.hanafiAsr,
          onChanged: (value) => setState(() => _prayer.hanafiAsr = value),
        ),
      ],
    );
  }

  Widget _focusSection() {
    final bool active = _focus.isActive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(_t('وضع التركيز', 'Focus mode')),
        if (active)
          ListTile(
            leading: const Icon(Icons.lock, color: AppColors.green),
            title: Text(
              '${_t('متبقي', 'Remaining')}: ${_focus.remaining.inMinutes} '
              '${_t('دقيقة', 'min')}',
            ),
            trailing: TextButton(
              onPressed: _stopFocus,
              child: Text(_t('فتح', 'Unlock')),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final int minutes in [15, 30, 60, 120])
                  ActionChip(
                    label: Text('$minutes ${_t('دقيقة', 'min')}'),
                    onPressed: () => _startFocus(minutes),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _permissionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(_t('الأذونات', 'Permissions')),
        for (final PermissionItem item in PermissionsService.items)
          ListTile(
            title: Text(widget.isArabic ? item.nameAr : item.nameEn),
            trailing: (_granted[item.id] ?? false)
                ? const Icon(Icons.check_circle, color: AppColors.green)
                : TextButton(
                    onPressed: () => _askPermission(item),
                    child: Text(_t('السماح', 'Allow')),
                  ),
          ),
        ListTile(
          leading: const Icon(Icons.settings),
          title: Text(_t('إعدادات النظام', 'System settings')),
          onTap: _permissions.openSystemSettings,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _prayerSection(),
        _focusSection(),
        _section(_t('الخزنة', 'Vault')),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: Text(_t('فتح الخزنة', 'Open vault')),
          onTap: _openVault,
        ),
        _permissionsSection(),
      ],
    );
  }
}
