import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_skeletonizer.dart';
import '../../core/widgets/status_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  List<Graduate> _grads = [];
  List<JobOpportunity> _jobs = [];
  List<JobApplication> _apps = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final dio = DioClient.instance.dio;
      final gRes = await dio.get('/api/Graduates');
      final jRes = await dio.get('/api/Jobs');
      _grads = (gRes.data as List).map((e) => Graduate.fromJson(e)).toList();
      _jobs = (jRes.data as List).map((e) => JobOpportunity.fromJson(e)).toList();
      if (SecurePrefs.hasPermission('Applications')) {
        final aRes = await dio.get('/api/Applications');
        _apps = (aRes.data as List).map((e) => JobApplication.fromJson(e)).toList();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final employed = _grads.where((g) => g.employmentStatus == 'موظف').length;
    final openJobs = _jobs.where((j) => j.isOpen && j.vacanciesCount > 0).toList();
    final vacancies = openJobs.fold<int>(0, (s, j) => s + j.vacanciesCount);
    final rate = _grads.isEmpty ? 0.0 : (employed / _grads.length) * 100;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مرحباً، ${SecurePrefs.userName}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(SecurePrefs.isAdmin ? 'المدير العام • صلاحيات كاملة' : 'مسؤول التوظيف',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFFF7C978))),
          ],
        ),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
      ),
      body: _loading
          ? const AppSkeletonizer()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppTheme.royalNavy, AppTheme.academicIndigo]),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.warmAmber, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('مؤشر التوظيف الفعلي للخريجين', style: TextStyle(color: Color(0xFFF7C978), fontSize: 12)),
                            const SizedBox(height: 4),
                            Text('${rate.toStringAsFixed(1)}% توظيف',
                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Text('$vacancies', style: const TextStyle(color: Color(0xFFF7C978), fontSize: 20, fontWeight: FontWeight.w900)),
                              const Text('شاغر متاح', style: TextStyle(color: Colors.white, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.85,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: [
                      _kpi('إجمالي الخريجين', '${_grads.length}', AppTheme.academicIndigo),
                      _kpi('خريجون موظفون', '$employed', AppTheme.careerTeal),
                      _kpi('الفرص المفتوحة', '${openJobs.length}', AppTheme.royalNavy),
                      _kpi('طلبات التوظيف', '${_apps.length}', AppTheme.interviewCoral),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('أحدث طلبات التوظيف', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ..._apps.take(5).map((a) => Card(
                        child: ListTile(
                          title: Text(a.graduate?.fullName ?? a.appCode, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${a.job?.jobTitle ?? ''} • ${a.job?.companyName ?? ''}'),
                          trailing: StatusBadge.fromStage(a.stage),
                        ),
                      )),
                ],
              ),
            ),
    );
  }

  Widget _kpi(String title, String val, Color c) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c)),
              Text(title, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );
}
