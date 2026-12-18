import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_skeletonizer.dart';
import '../../core/widgets/status_badge.dart';

class GraduatesScreen extends StatefulWidget {
  const GraduatesScreen({super.key});

  @override
  State<GraduatesScreen> createState() => _GraduatesScreenState();
}

class _GraduatesScreenState extends State<GraduatesScreen> {
  static const _statuses = ['الكل', 'باحث عن عمل', 'تحت التدريب', 'موظف'];
  List<Graduate> _list = [];
  List<AcademicTrack> _tracks = [];
  String _selectedStatus = 'الكل';
  String _query = '';
  bool _loading = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final dio = DioClient.instance.dio;
      final res = await dio.get('/api/Graduates');
      final tRes = await dio.get('/api/Tracks');
      _list = (res.data as List).map((e) => Graduate.fromJson(e)).toList();
      _tracks = (tRes.data as List).map((e) => AcademicTrack.fromJson(e)).toList();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([Graduate? grad]) async {
    final nameCtrl = TextEditingController(text: grad?.fullName ?? '');
    final phoneCtrl = TextEditingController(text: grad?.phone ?? '');
    final yearCtrl = TextEditingController(text: '${grad?.graduationYear ?? 2026}');
    final gpaCtrl = TextEditingController(text: (grad?.gpa ?? 3.25).toStringAsFixed(2));
    final skillsCtrl = TextEditingController(text: grad?.skillsSummary ?? '');
    int trackId = grad?.trackID ?? (_tracks.isNotEmpty ? _tracks.first.trackID : 1);
    String empStatus = grad?.employmentStatus ?? 'باحث عن عمل';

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
                Text(grad == null ? 'إضافة خريج جديد' : 'تعديل ملف الخريج',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
                const SizedBox(height: 8),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                const SizedBox(height: 8),
                if (_tracks.isNotEmpty)
                  DropdownButtonFormField<int>(
                    value: _tracks.any((t) => t.trackID == trackId) ? trackId : _tracks.first.trackID,
                    decoration: const InputDecoration(labelText: 'التخصص الأكاديمي'),
                    items: _tracks.map((t) => DropdownMenuItem(value: t.trackID, child: Text(t.trackName, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setM(() => trackId = v ?? trackId),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextField(controller: yearCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سنة التخرج'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: gpaCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المعدل (4.00)'))),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _statuses.contains(empStatus) && empStatus != 'الكل' ? empStatus : 'باحث عن عمل',
                  decoration: const InputDecoration(labelText: 'الحالة الوظيفية'),
                  items: const ['باحث عن عمل', 'تحت التدريب', 'موظف']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setM(() => empStatus = v ?? empStatus),
                ),
                const SizedBox(height: 8),
                TextField(controller: skillsCtrl, decoration: const InputDecoration(labelText: 'المهارات والخبرات')),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () async {
                          final dto = Graduate(
                            graduateID: grad?.graduateID ?? 0,
                            alumniCode: grad?.alumniCode ?? '',
                            fullName: nameCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                            email: grad?.email ?? '',
                            trackID: trackId,
                            graduationYear: int.tryParse(yearCtrl.text.trim()) ?? 2026,
                            gpa: double.tryParse(gpaCtrl.text.trim()) ?? 3.20,
                            skillsSummary: skillsCtrl.text.trim(),
                            employmentStatus: empStatus,
                          ).toJson();
                          try {
                            if (grad == null) {
                              await DioClient.instance.dio.post('/api/Graduates', data: dto);
                            } else {
                              await DioClient.instance.dio.put('/api/Graduates/${grad.graduateID}', data: dto);
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                            _load();
                          } catch (e) {
                            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                          }
                        },
                        child: const Text('حفظ بيانات الخريج'),
                      ),
                    ),
                    if (grad != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.dangerCrimson,
                            side: const BorderSide(color: AppTheme.dangerCrimson),
                          ),
                          onPressed: () async {
                            try {
                              await DioClient.instance.dio.delete('/api/Graduates/${grad.graduateID}');
                              if (ctx.mounted) Navigator.pop(ctx);
                              _load();
                            } catch (e) {
                              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                            }
                          },
                          child: const Text('حذف'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
    yearCtrl.dispose();
    gpaCtrl.dispose();
    skillsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _list.where((g) {
      if (_selectedStatus != 'الكل' && g.employmentStatus != _selectedStatus) return false;
      if (_query.isEmpty) return true;
      return '${g.fullName} ${g.phone} ${g.alumniCode}'.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('سجل الخريجين')),
      floatingActionButton: SecurePrefs.hasPermission('Graduates')
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              backgroundColor: AppTheme.warmAmber,
              foregroundColor: AppTheme.royalNavy,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('إضافة خريج', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: TextField(
              decoration: const InputDecoration(hintText: 'ابحث بالاسم أو الهاتف أو EF-xxxxx...', prefixIcon: Icon(Icons.search)),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 400), () => setState(() => _query = v.trim()));
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _statuses.map((s) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(s),
                  selected: _selectedStatus == s,
                  onSelected: (_) => setState(() => _selectedStatus = s),
                ),
              )).toList(),
            ),
          ),
          Expanded(
            child: _loading
                ? const AppSkeletonizer()
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 88),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final g = items[i];
                        final isEmp = g.employmentStatus == 'موظف';
                        return Card(
                          child: ListTile(
                            onTap: SecurePrefs.hasPermission('Graduates') ? () => _openEditor(g) : null,
                            title: Text(g.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${g.alumniCode} • ${g.track?.trackName ?? ''} • معدل ${g.gpa.toStringAsFixed(2)}'),
                            trailing: StatusBadge(
                              label: g.employmentStatus,
                              color: isEmp ? AppTheme.careerTeal : AppTheme.academicIndigo,
                              icon: isEmp ? Icons.work_rounded : Icons.person_search_rounded,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
