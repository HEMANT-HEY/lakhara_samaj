import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../utils/language_provider.dart';
import 'home_screen.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _phoneCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscurePin = true;
  late AnimationController _animCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;
  final _lang = LanguageProvider();

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn));
    _animCtrl.forward();
    _lang.addListener(_rebuild);
  }

  @override
  void dispose() {
    _lang.removeListener(_rebuild);
    _animCtrl.dispose();
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final user = await FirebaseService.login(_phoneCtrl.text.trim(), _pinCtrl.text.trim());
      if (!mounted) return;
      setState(() => _loading = false);

      if (user != null) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()), (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_lang.get('invalid_login')), backgroundColor: AppColors.error));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: ${e.toString()}'), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const SizedBox(height: 20),
              // Language Toggle at top right
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => _lang.toggle(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.translate_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(_lang.isHindi ? 'English' : 'हिंदी',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              _buildHeader(),
              const SizedBox(height: 40),
              FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(position: _slideAnim, child: _buildCard()),
              ),
              const SizedBox(height: 24),
              _buildRegisterLink(),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 24, spreadRadius: 4)],
        ),
        child: const Icon(Icons.people_rounded, size: 42, color: Colors.white),
      ),
      const SizedBox(height: 16),
      ShaderMask(
        shaderCallback: (b) => const LinearGradient(colors: [AppColors.gold, AppColors.primaryLight]).createShader(b),
        child: Text(_lang.get('app_name'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
      ),
      const SizedBox(height: 4),
      const Text('लखारा समाज', style: TextStyle(fontSize: 14, color: AppColors.textSecondary, letterSpacing: 2)),
    ]);
  }

  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF2A1100), Color(0xFF1A0800)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 30, offset: const Offset(0, 10))],
      ),
      padding: const EdgeInsets.all(28),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_lang.get('welcome_back'),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(_lang.get('login_subtitle'),
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 28),

          Text(_lang.get('mobile_number'), style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: '9876543210',
              prefixIcon: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                  borderRadius: BorderRadius.circular(8)),
                child: const Text('+91', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return _lang.isHindi ? 'मोबाइल नंबर डालें' : 'Enter mobile number';
              if (v.length != 10) return _lang.isHindi ? '10 अंकों का नंबर डालें' : 'Enter valid 10-digit number';
              if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) return _lang.isHindi ? 'सही मोबाइल नंबर डालें' : 'Enter valid Indian mobile number';
              return null;
            },
          ),
          const SizedBox(height: 20),

          Text(_lang.get('pin_label'), style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _pinCtrl,
            keyboardType: TextInputType.number,
            obscureText: _obscurePin,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 8),
            decoration: InputDecoration(
              hintText: '● ● ● ●',
              prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.textHint),
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscurePin = !_obscurePin),
                child: Icon(_obscurePin ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppColors.textHint),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return _lang.isHindi ? 'PIN डालें' : 'Enter PIN';
              if (v.length != 4) return _lang.isHindi ? 'PIN 4 अंकों का होना चाहिए' : 'PIN must be 4 digits';
              return null;
            },
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity, height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: ElevatedButton(
                onPressed: _loading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text(_lang.get('login'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(_lang.get('no_account'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationScreen())),
        child: ShaderMask(
          shaderCallback: (b) => const LinearGradient(colors: [AppColors.gold, AppColors.primary]).createShader(b),
          child: Text(_lang.get('register_here'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    ]);
  }
}
