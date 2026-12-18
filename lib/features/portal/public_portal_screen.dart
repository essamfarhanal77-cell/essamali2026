import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/network/dio_client.dart';
import '../../core/widgets/app_skeletonizer.dart';

class PublicPortalScreen extends StatefulWidget {
  const PublicPortalScreen({super.key});

  @override
  State<PublicPortalScreen> createState() => _PublicPortalScreenState();
}

class _PublicPortalScreenState extends State<PublicPortalScreen> {
  String _tab = 'jobs';
  List<JobOpportunity> _jobs = [];
  List<AcademicTrack> _tracks = [];
  bool _loading = true;

  final _lookupCtrl = TextEditingController();
  Graduate? _foundGrad;
  List<JobApplication> _foundApps = [];

  final _regName = TextEditingController();
  final _regPhone = TextEditingController();
  final _regGpa = TextEditingController(text: '3.40');
  final _regSkills = TextEditingController();
  int? _regTrackId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _lookupCtrl.dispose();
    _regName.dispose();
    _regPhone.dispose();
    _regGpa.dispose();
    _regSkills.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await DioClient.instance.dio.get('/api/Public/PortalData');
      final data = res.data as Map<String, dynamic>;
      _jobs = ((data['jobs'] ?? []) as List).map((e) => JobOpportunity.fromJson(e)).toList();
      _tracks = ((data['tracks'] ?? []) as List).map((e) => AcademicTrack.fromJson(e)).toList();
      _regTrackId ??= _tracks.isNotEmpty ? _tracks.first.trackID : null;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _lookupProfile() async {
    final key = _lookupCtrl.text.trim();
    if (key.isEmpty) return;
    try {
      final res = await DioClient.instance.dio.get('/api/Public/Profile/${Uri.encodeComponent(key)}');
      final data = res.data as Map<String, dynamic>;
      setState(() {
        _foundGrad = Graduate.fromJson(data['graduate'] as Map<String, dynamic>);
        _foundApps = ((data['applications'] ?? []) as List).map((e) => JobApplication.fromJson(e)).toList();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    }
  }

  Future<void> _registerAlumni() async {
    try {
      final res = await DioClient.instance.dio.post('/api/Public/RegisterAlumni', data: {
        'fullName': _regName.text.trim(),
        'phone': _regPhone.text.trim(),
        'trackID': _regTrackId ?? 0,
        'graduationYear': 2026,
        'gpa': double.tryParse(_regGpa.text.trim()) ?? 3.2,
        'skillsSummary': _regSkills.text.trim(),
      });
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ?? 'تم تسجيل ملفك بنجاح!';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DioClient.extractError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بوابة الخريجين العامة')),
      body: _loading
          ? const AppSkeletonizer()
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'jobs', label: Text('الوظائف')),
                    ButtonSegment(value: 'profile', label: Text('ملفي')),
                    ButtonSegment(value: 'register', label: Text('تسجيل جديد')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (s) => setState(() => _tab = s.first),
                ),
                const SizedBox(height: 12),
                if (_tab == 'jobs')
                  ..._jobs.map((j) => Card(
                        child: ListTile(
                          title: Text(j.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${j.companyName} • ${j.city} • ${j.vacanciesCount} شواغر'),
                        ),
                      )),
                if (_tab == 'profile') ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: _lookupCtrl, decoration: const InputDecoration(labelText: 'الرقم الجامعي أو الهاتف (مثل EF-20261)')),
                          const SizedBox(height: 10),
                          FilledButton(onPressed: _lookupProfile, child: const Text('عرض ملفي وطلباتي')),
                        ],
                      ),
                    ),
                  ),
                  if (_foundGrad != null)
                    Card(
                      child: ListTile(
                        title: Text(_foundGrad!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${_foundGrad!.alumniCode} • معدل ${_foundGrad!.gpa.toStringAsFixed(2)} • طلباتي: ${_foundApps.length}'),
                      ),
                    ),
                ],
                if (_tab == 'register')
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: _regName, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
                          const SizedBox(height: 8),
                          TextField(controller: _regPhone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                          const SizedBox(height: 8),
                          if (_tracks.isNotEmpty)
                            DropdownButtonFormField<int>(
                              value: _regTrackId,
                              decoration: const InputDecoration(labelText: 'التخصص الأكاديمي'),
                              items: _tracks.map((t) => DropdownMenuItem(value: t.trackID, child: Text(t.trackName, overflow: TextOverflow.ellipsis))).toList(),
                              onChanged: (v) => setState(() => _regTrackId = v),
                            ),
                          const SizedBox(height: 8),
                          TextField(controller: _regGpa, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المعدل التراكمي')),
                          const SizedBox(height: 8),
                          TextField(controller: _regSkills, decoration: const InputDecoration(labelText: 'المهارات')),
                          const SizedBox(height: 12),
                          FilledButton(onPressed: _registerAlumni, child: const Text('إنشاء ملفي الأكاديمي')),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
