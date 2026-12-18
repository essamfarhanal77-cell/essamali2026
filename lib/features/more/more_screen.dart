import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/models.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_prefs.dart';
import '../../core/theme/app_theme.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  String _section = 'tracks';
  List<AcademicTrack> _tracks = [];
  List<AppUser> _users = [];
  late final TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: SecurePrefs.serverUrl);
    _load();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final tRes = await DioClient.instance.dio.get('/api/Tracks');
      _tracks = (tRes.data as List).map((e) => AcademicTrack.fromJson(e)).toList();
      if (SecurePrefs.isAdmin) {
        final uRes = await DioClient.instance.dio.get('/api/Users');
        _users = (uRes.data as List).map((e) => AppUser.fromJson(e)).toList();
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    }
  }

  Future<void> _openTrackEditor([AcademicTrack? track]) async {
    final nameCtrl = TextEditingController(text: track?.trackName ?? '');
    final colCtrl = TextEditingController(text: track?.collegeName ?? '');
    final gpaCtrl = TextEditingController(text: (track?.minGpaForHonor ?? 3.50).toStringAsFixed(2));
    final fieldsCtrl = TextEditingController(text: track?.careerFields ?? '');
    bool active = track?.isActive ?? true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: StatefulBuilder(
          builder: (ctx, setM) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(track == null ? 'إضافة تخصص أكاديمي' : 'تعديل التخصص الأكاديمي',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم التخصص')),
                const SizedBox(height: 8),
                TextField(controller: colCtrl, decoration: const InputDecoration(labelText: 'اسم الكلية')),
                const SizedBox(height: 8),
                TextField(controller: gpaCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'معدل مرتبة الشرف')),
                const SizedBox(height: 8),
                TextField(controller: fieldsCtrl, decoration: const InputDecoration(labelText: 'المجالات المهنية')),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('التخصص مفعّل'), value: active, onChanged: (v) => setM(() => active = v)),
                FilledButton(
                  onPressed: () async {
                    final dto = AcademicTrack(
                      trackID: track?.trackID ?? 0,
                      trackName: nameCtrl.text.trim(),
                      collegeName: colCtrl.text.trim(),
                      minGpaForHonor: double.tryParse(gpaCtrl.text.trim()) ?? 3.5,
                      careerFields: fieldsCtrl.text.trim(),
                      isActive: active,
                    ).toJson();
                    try {
                      if (track == null) {
                        await DioClient.instance.dio.post('/api/Tracks', data: dto);
                      } else {
                        await DioClient.instance.dio.put('/api/Tracks/${track.trackID}', data: dto);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      _load();
                    } catch (e) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                    }
                  },
                  child: const Text('حفظ التخصص'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    colCtrl.dispose();
    gpaCtrl.dispose();
    fieldsCtrl.dispose();
  }

  Future<void> _openUserEditor([AppUser? user]) async {
    final nameCtrl = TextEditingController(text: user?.userName ?? '');
    final passCtrl = TextEditingController();
    String role = user?.role ?? 'HrOfficer';
    final selectedPerms = <String>{
      if (user == null) ...['Applications', 'Graduates']
      else if (user.permissions == 'ALL') ...['Applications', 'Graduates', 'Jobs', 'Tracks']
      else ...user.permissions.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty),
    };
    bool active = user?.isActive ?? true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: StatefulBuilder(
          builder: (ctx, setM) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(user == null ? 'إضافة مستخدم جديد' : 'تعديل المستخدم ${user.userName}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المستخدم')),
                const SizedBox(height: 8),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(labelText: user == null ? 'كلمة المرور' : 'كلمة مرور جديدة (اختياري)'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: role == 'Admin' ? 'Admin' : 'HrOfficer',
                  decoration: const InputDecoration(labelText: 'الدور الوظيفي'),
                  items: const [
                    DropdownMenuItem(value: 'Admin', child: Text('Admin (مدير عام)')),
                    DropdownMenuItem(value: 'HrOfficer', child: Text('HrOfficer (مسؤول توظيف)')),
                  ],
                  onChanged: (v) => setM(() => role = v ?? 'HrOfficer'),
                ),
                if (role != 'Admin') ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: const ['Applications', 'Graduates', 'Jobs', 'Tracks'].map((p) => FilterChip(
                      label: Text(p),
                      selected: selectedPerms.contains(p),
                      onSelected: (sel) => setM(() => sel ? selectedPerms.add(p) : selectedPerms.remove(p)),
                    )).toList(),
                  ),
                ],
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('الحساب مفعّل'), value: active, onChanged: (v) => setM(() => active = v)),
                FilledButton(
                  onPressed: () async {
                    final payload = {
                      'userID': user?.userID ?? 0,
                      'userName': nameCtrl.text.trim(),
                      'password': passCtrl.text,
                      'role': role,
                      'permissions': role == 'Admin' ? 'ALL' : selectedPerms.join(','),
                      'isActive': active,
                    };
                    try {
                      if (user == null) {
                        await DioClient.instance.dio.post('/api/Users', data: payload);
                      } else {
                        await DioClient.instance.dio.put('/api/Users/${user.userID}', data: payload);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      _load();
                    } catch (e) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                    }
                  },
                  child: const Text('حفظ المستخدم'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    passCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canAddTrack = _section == 'tracks' && SecurePrefs.hasPermission('Tracks');
    final canAddUser = _section == 'users' && SecurePrefs.isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('التخصصات والصلاحيات والإعدادات')),
      floatingActionButton: (canAddTrack || canAddUser)
          ? FloatingActionButton.extended(
              onPressed: () => canAddTrack ? _openTrackEditor() : _openUserEditor(),
              backgroundColor: AppTheme.warmAmber,
              foregroundColor: AppTheme.royalNavy,
              icon: const Icon(Icons.add_rounded),
              label: Text(canAddTrack ? 'تخصص جديد' : 'مستخدم جديد', style: const TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
        children: [
          SegmentedButton<String>(
            segments: [
              const ButtonSegment(value: 'tracks', label: Text('التخصصات')),
              if (SecurePrefs.isAdmin) const ButtonSegment(value: 'users', label: Text('المستخدمون')),
              const ButtonSegment(value: 'settings', label: Text('الإعدادات')),
            ],
            selected: {_section},
            onSelectionChanged: (s) => setState(() => _section = s.first),
          ),
          const SizedBox(height: 14),
          if (_section == 'tracks')
            ..._tracks.map((t) => Card(
                  child: ListTile(
                    onTap: SecurePrefs.hasPermission('Tracks') ? () => _openTrackEditor(t) : null,
                    title: Text(t.trackName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${t.collegeName} • شرف: ${t.minGpaForHonor.toStringAsFixed(2)}'),
                  ),
                )),
          if (_section == 'users' && SecurePrefs.isAdmin)
            ..._users.map((u) => Card(
                  child: ListTile(
                    onTap: () => _openUserEditor(u),
                    title: Text(u.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${u.role} • الصلاحيات: ${u.permissions}'),
                    trailing: Icon(u.isActive ? Icons.verified_user : Icons.block),
                  ),
                )),
          if (_section == 'settings') ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('مظهر التطبيق', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                        ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                        ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
                      ],
                      selected: {SecurePrefs.themeMode.value},
                      onSelectionChanged: (s) => setState(() => SecurePrefs.setTheme(s.first)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _urlCtrl,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'رابط خادم الـ API'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () async {
                        await SecurePrefs.saveServerUrl(_urlCtrl.text);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('تم حفظ رابط الخادم: ${SecurePrefs.serverUrl}')),
                          );
                        }
                      },
                      child: const Text('حفظ رابط الخادم'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await SecurePrefs.clearSession();
                if (context.mounted) context.go('/login');
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ],
      ),
    );
  }
}
