import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_skeletonizer.dart';
import '../../core/widgets/status_badge.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  static const _filters = ['الكل', 'المتاحة', 'صنعاء', 'عدن', 'تعز'];
  List<JobOpportunity> _jobs = [];
  String _selectedFilter = 'الكل';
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
      final res = await DioClient.instance.dio.get('/api/Jobs');
      _jobs = (res.data as List).map((e) => JobOpportunity.fromJson(e)).toList();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([JobOpportunity? job]) async {
    final titleCtrl = TextEditingController(text: job?.jobTitle ?? '');
    final compCtrl = TextEditingController(text: job?.companyName ?? '');
    final cityCtrl = TextEditingController(text: job?.city ?? 'صنعاء');
    final salCtrl = TextEditingController(text: (job?.monthlySalary ?? 200000).toStringAsFixed(0));
    final gpaCtrl = TextEditingController(text: (job?.requiredMinGpa ?? 2.80).toStringAsFixed(2));
    final vacCtrl = TextEditingController(text: '${job?.vacanciesCount ?? 3}');
    final reqCtrl = TextEditingController(text: job?.requirements ?? '');
    bool isOpen = job?.isOpen ?? true;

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
                Text(job == null ? 'نشر فرصة وظيفية جديدة' : 'تعديل الفرصة الوظيفية',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'المسمى الوظيفي')),
                const SizedBox(height: 8),
                TextField(controller: compCtrl, decoration: const InputDecoration(labelText: 'الجهة الموظفة / الشركة')),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'المدينة'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: salCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الراتب (ر.ي)'))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextField(controller: gpaCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'أدنى معدل'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: vacCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد الشواغر'))),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(controller: reqCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'متطلبات الوظيفة')),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('الوظيفة متاحة للتقديم'),
                  value: isOpen,
                  onChanged: (v) => setM(() => isOpen = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () async {
                          final dto = JobOpportunity(
                            jobID: job?.jobID ?? 0,
                            jobTitle: titleCtrl.text.trim(),
                            companyName: compCtrl.text.trim(),
                            city: cityCtrl.text.trim().isEmpty ? 'صنعاء' : cityCtrl.text.trim(),
                            jobType: job?.jobType ?? 'دوام كامل',
                            monthlySalary: double.tryParse(salCtrl.text.trim()) ?? 0,
                            requiredMinGpa: double.tryParse(gpaCtrl.text.trim()) ?? 2.5,
                            vacanciesCount: int.tryParse(vacCtrl.text.trim()) ?? 1,
                            requirements: reqCtrl.text.trim(),
                            isOpen: isOpen,
                          ).toJson();
                          try {
                            if (job == null) {
                              await DioClient.instance.dio.post('/api/Jobs', data: dto);
                            } else {
                              await DioClient.instance.dio.put('/api/Jobs/${job.jobID}', data: dto);
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                            _load();
                          } catch (e) {
                            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
                          }
                        },
                        child: const Text('حفظ الفرصة الوظيفية'),
                      ),
                    ),
                    if (job != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.dangerCrimson,
                            side: const BorderSide(color: AppTheme.dangerCrimson),
                          ),
                          onPressed: () async {
                            try {
                              await DioClient.instance.dio.delete('/api/Jobs/${job.jobID}');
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
    titleCtrl.dispose();
    compCtrl.dispose();
    cityCtrl.dispose();
    salCtrl.dispose();
    gpaCtrl.dispose();
    vacCtrl.dispose();
    reqCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _jobs.where((j) {
      if (_selectedFilter == 'المتاحة' && !(j.isOpen && j.vacanciesCount > 0)) return false;
      if (const ['صنعاء', 'عدن', 'تعز'].contains(_selectedFilter) && j.city != _selectedFilter) return false;
      if (_query.isEmpty) return true;
      return '${j.jobTitle} ${j.companyName} ${j.city}'.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الفرص الوظيفية')),
      floatingActionButton: SecurePrefs.hasPermission('Jobs')
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              backgroundColor: AppTheme.warmAmber,
              foregroundColor: AppTheme.royalNavy,
              icon: const Icon(Icons.add_business_rounded),
              label: const Text('فرصة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: TextField(
              decoration: const InputDecoration(hintText: 'ابحث بالمسمى الوظيفي أو الشركة أو المدينة...', prefixIcon: Icon(Icons.search)),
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
              children: _filters.map((f) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(f),
                  selected: _selectedFilter == f,
                  onSelected: (_) => setState(() => _selectedFilter = f),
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
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final j = filtered[i];
                        final open = j.isOpen && j.vacanciesCount > 0;
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                            onTap: SecurePrefs.hasPermission('Jobs') ? () => _openEditor(j) : null,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(child: Text(j.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                                      StatusBadge(
                                        label: open ? '${j.vacanciesCount} شواغر' : 'مغلقة',
                                        color: open ? AppTheme.careerTeal : AppTheme.dangerCrimson,
                                        icon: open ? Icons.check_circle_outline : Icons.lock_outline,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text('${j.companyName} • ${j.city} • ${j.jobType}'),
                                  const SizedBox(height: 6),
                                  Text('الراتب: ${j.monthlySalary.toStringAsFixed(0)} ر.ي • أدنى معدل: ${j.requiredMinGpa.toStringAsFixed(2)}',
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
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
