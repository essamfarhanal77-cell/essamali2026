import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_skeletonizer.dart';
import '../../core/widgets/status_badge.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  static const _stages = ['الكل', 'قيد المراجعة', 'مقابلة شخصية', 'مقبول للتوظيف', 'معتذر'];
  List<JobApplication> _apps = [];
  String _selectedStage = 'الكل';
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
      final res = await DioClient.instance.dio.get(
        '/api/Applications',
        queryParameters: _selectedStage == 'الكل' ? null : {'stage': _selectedStage},
      );
      _apps = (res.data as List).map((e) => JobApplication.fromJson(e)).toList();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openApplySheet() async {
    try {
      final dio = DioClient.instance.dio;
      final gRes = await dio.get('/api/Graduates');
      final jRes = await dio.get('/api/Jobs');
      final grads = (gRes.data as List).map((e) => Graduate.fromJson(e)).toList();
      final openJobs = (jRes.data as List)
          .map((e) => JobOpportunity.fromJson(e))
          .where((j) => j.isOpen && j.vacanciesCount > 0)
          .toList();
      if (!mounted) return;
      if (grads.isEmpty || openJobs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يجب توفر خريج واحد ووظيفة متاحة واحدة على الأقل.')),
        );
        return;
      }

      String selectedCode = grads.first.alumniCode;
      int selectedJobId = openJobs.first.jobID;
      final noteCtrl = TextEditingController();

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: StatefulBuilder(
            builder: (ctx, setM) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('تسجيل ترشيح خريج لوظيفة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCode,
                  decoration: const InputDecoration(labelText: 'اختر الخريج'),
                  items: grads
                      .map((g) => DropdownMenuItem(
                            value: g.alumniCode,
                            child: Text('${g.fullName} (${g.alumniCode} • ${g.gpa.toStringAsFixed(2)})', overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) => setM(() => selectedCode = v ?? selectedCode),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: selectedJobId,
                  decoration: const InputDecoration(labelText: 'اختر الفرصة الوظيفية'),
                  items: openJobs
                      .map((j) => DropdownMenuItem(
                            value: j.jobID,
                            child: Text('${j.jobTitle} — ${j.companyName}', overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) => setM(() => selectedJobId = v ?? selectedJobId),
                ),
                const SizedBox(height: 10),
                TextField(controller: noteCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'نبذة عن المؤهلات والخبرة')),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () async {
                    try {
                      await DioClient.instance.dio.post('/api/Applications/Apply', data: {
                        'alumniCodeOrPhone': selectedCode,
                        'jobID': selectedJobId,
                        'coverNote': noteCtrl.text.trim(),
                      });
                      if (ctx.mounted) Navigator.pop(ctx);
                      _load();
                    } catch (e) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                    }
                  },
                  child: const Text('اعتماد الترشيح +'),
                ),
              ],
            ),
          ),
        ),
      );
      noteCtrl.dispose();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    }
  }

  Future<void> _openUpdateSheet(JobApplication app) async {
    String stage = app.stage;
    final fbCtrl = TextEditingController(text: app.hrFeedback);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: StatefulBuilder(
          builder: (ctx, setM) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('تحديث مرحلة الطلب ${app.appCode}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: _stages.where((s) => s != 'الكل').map((s) => ChoiceChip(
                  label: Text(s),
                  selected: stage == s,
                  onSelected: (_) => setM(() => stage = s),
                )).toList(),
              ),
              const SizedBox(height: 10),
              TextField(controller: fbCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'ملاحظات لجنة التوظيف')),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () async {
                        try {
                          await DioClient.instance.dio.post('/api/Applications/UpdateStage', data: {
                            'applicationID': app.applicationID,
                            'stage': stage,
                            'hrFeedback': fbCtrl.text.trim(),
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                          _load();
                        } catch (e) {
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                        }
                      },
                      child: const Text('حفظ التحديث ★'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.dangerCrimson,
                        side: const BorderSide(color: AppTheme.dangerCrimson),
                      ),
                      onPressed: () async {
                        try {
                          await DioClient.instance.dio.delete('/api/Applications/${app.applicationID}');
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
              ),
            ],
          ),
        ),
      ),
    );
    fbCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _apps.where((a) {
      if (_query.isEmpty) return true;
      final hay = '${a.appCode} ${a.graduate?.fullName ?? ''} ${a.job?.jobTitle ?? ''}'.toLowerCase();
      return hay.contains(_query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('طلبات التوظيف والمقابلات')),
      floatingActionButton: SecurePrefs.hasPermission('Applications')
          ? FloatingActionButton.extended(
              onPressed: _openApplySheet,
              backgroundColor: AppTheme.warmAmber,
              foregroundColor: AppTheme.royalNavy,
              icon: const Icon(Icons.add_rounded),
              label: const Text('ترشيح جديد', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: TextField(
              decoration: const InputDecoration(hintText: 'ابحث برمز الطلب أو الخريج أو الوظيفة...', prefixIcon: Icon(Icons.search)),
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
              children: _stages.map((s) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(s),
                  selected: _selectedStage == s,
                  onSelected: (_) {
                    setState(() => _selectedStage = s);
                    _load();
                  },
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
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final a = filtered[i];
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                            onTap: () => _openUpdateSheet(a),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(a.appCode, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      StatusBadge.fromStage(a.stage),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(a.graduate?.fullName ?? '-', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                  Text('${a.job?.jobTitle ?? '-'} • ${a.job?.companyName ?? ''}', style: const TextStyle(fontSize: 12.5)),
                                  if (a.hrFeedback.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(a.hrFeedback, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary)),
                                  ],
                                ],
                              ),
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
