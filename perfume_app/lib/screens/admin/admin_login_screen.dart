import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';
import '../../utils/app_strings.dart';
import '../../widgets/widgets.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  void _login(AppStrings s, AppProvider provider) {
    if (_passCtrl.text.trim() == kAdminPassword) {
      provider.setAdmin(true);
      Navigator.pushReplacementNamed(context, '/admin-dashboard');
    } else {
      setState(() => _error = s.wrongPassword);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(s.adminLogin),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kPaddingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: kSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: kGold.withOpacity(0.3), width: 2),
                ),
                child: const Icon(Icons.admin_panel_settings_outlined,
                    color: kGold, size: 48),
              ),
              const SizedBox(height: 24),
              const GoldDivider(),
              const SizedBox(height: 24),

              Text(
                s.adminPanel,
                style: const TextStyle(
                  color: kText,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 32),

              // Password field
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                style: const TextStyle(color: kText),
                decoration: InputDecoration(
                  labelText: s.password,
                  hintText: s.passwordHint,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: kTextSecondary,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  errorText: _error,
                ),
                onSubmitted: (_) => _login(s, provider),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () => _login(s, provider),
                icon: const Icon(Icons.login_rounded, size: 18),
                label: Text(s.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
