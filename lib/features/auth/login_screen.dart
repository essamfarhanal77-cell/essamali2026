import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_prefs.dart';
import '../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController(text: 'essam');
  final _passCtrl = TextEditingController(text: 'essam');
  final _urlCtrl = TextEditingController(text: SecurePrefs.serverUrl);
  bool _loading = false;
  bool _testing = false;
  bool _obscure = true;
  String? _statusMsg;
  bool _statusOk = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _statusMsg = null;
    });
    await SecurePrefs.saveServerUrl(_urlCtrl.text);
    try {
      final res = await DioClient.instance.dio.get('/api/Auth/Status');
      final data = res.data as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _statusOk = true;
        _statusMsg = 'متصل بنجاح • المستخدمون: ${data['usersCount']} • الخريجون: ${data['graduatesCount']}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusOk = false;
        _statusMsg = DioClient.extractError(e);
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _login() async {
    setState(() => _loading = true);
    await SecurePrefs.saveServerUrl(_urlCtrl.text);
    try {
      final res = await DioClient.instance.dio.post('/api/Auth/Login', data: {
        'username': _userCtrl.text.trim(),
        'password': _passCtrl.text,
      });
      final d = res.data as Map<String, dynamic>;
      await SecurePrefs.saveSession(
        jwt: d['token'].toString(),
        user: _userCtrl.text.trim(),
        userRole: (d['role'] ?? 'HrOfficer').toString(),
        userPerms: (d['permissions'] ?? '').toString(),
      );
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DioClient.extractError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.royalNavy, AppTheme.academicIndigo]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.warmAmber, width: 2),
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.warmAmber,
                    child: Text('م ع', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.royalNavy)),
                  ),
                  SizedBox(height: 12),
                  Text('بوابة مسار عصام للخريجين والتوظيف',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                  SizedBox(height: 4),
                  Text('صاحب المنظومة والمدير العام: عصام فرحان',
                      style: TextStyle(color: Color(0xFFF7C978), fontSize: 12.5)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('تسجيل دخول الإدارة ومسؤولي التوظيف', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _userCtrl,
                      decoration: const InputDecoration(labelText: 'اسم المستخدم', prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('تسجيل الدخول الآمن (JWT)'),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              child: ExpansionTile(
                leading: const Icon(Icons.dns_rounded),
                title: const Text('إعدادات الاتصال بالخادم (API)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(_urlCtrl.text, maxLines: 1, overflow: TextOverflow.ellipsis),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  TextField(
                    controller: _urlCtrl,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'رابط الـ API (LAN أو Cloudflare HTTPS)',
                      hintText: 'http://192.168.1.100:5095',
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _testing ? null : _testConnection,
                    icon: const Icon(Icons.wifi_tethering_rounded),
                    label: Text(_testing ? 'جارٍ فحص الاتصال...' : 'اختبار الاتصال بالخادم'),
                  ),
                  if (_statusMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _statusMsg!,
                      style: TextStyle(
                        color: _statusOk ? AppTheme.careerTeal : AppTheme.dangerCrimson,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => context.push('/portal'),
              icon: const Icon(Icons.school_rounded),
              label: const Text('دخول بوابة الخريجين العامة (بدون حساب)'),
            ),
          ],
        ),
      ),
    );
  }
}
