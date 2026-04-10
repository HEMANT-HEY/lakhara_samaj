import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../utils/language_provider.dart';
import 'login_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _pageCtrl = PageController();
  int _step = 0;
  final int _totalSteps = 5;
  File? _profileImage;
  bool _loading = false;
  bool _obscurePin = true;
  bool _obscureConfirm = true;
  final _lang = LanguageProvider();

  final _formKeys = List.generate(5, (_) => GlobalKey<FormState>());

  // Step 1 - Personal Info
  final _nameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _gotraCtrl = TextEditingController();
  final _casteCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();

  // Step 2 - Address
  final _tempAddrCtrl = TextEditingController();
  final _permAddrCtrl = TextEditingController();

  // Step 3 - Your Details
  final _qualCtrl = TextEditingController();
  final _workCtrl = TextEditingController();
  final _wifeCtrl = TextEditingController();
  final _maternalCtrl = TextEditingController();

  // Step 4 - Parent Details
  final _parentQualCtrl = TextEditingController();
  final _parentWorkCtrl = TextEditingController();
  final _parentWifeCtrl = TextEditingController();
  final _parentMaternalCtrl = TextEditingController();

  // Step 5 - Children
  List<Map<String, TextEditingController>> _children = [];

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose(); _fatherNameCtrl.dispose(); _gotraCtrl.dispose();
    _casteCtrl.dispose(); _mobileCtrl.dispose(); _pinCtrl.dispose(); _confirmPinCtrl.dispose();
    _tempAddrCtrl.dispose(); _permAddrCtrl.dispose();
    _qualCtrl.dispose(); _workCtrl.dispose(); _wifeCtrl.dispose(); _maternalCtrl.dispose();
    _parentQualCtrl.dispose(); _parentWorkCtrl.dispose();
    _parentWifeCtrl.dispose(); _parentMaternalCtrl.dispose();
    for (final c in _children) c.values.forEach((v) => v.dispose());
    super.dispose();
  }

  void _addChild() {
    setState(() => _children.add({
      'name': TextEditingController(),
      'qual': TextEditingController(),
      'work': TextEditingController(),
      'spouse': TextEditingController(),
      'maternal': TextEditingController(),
    }));
  }

  void _removeChild(int i) {
    _children[i].values.forEach((v) => v.dispose());
    setState(() => _children.removeAt(i));
  }

  // ─── Validators ───────────────────────────────────────────────────────────
  String? _required(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }

  String? _nameValidator(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    if (v.trim().length < 3) return '$field must be at least 3 characters';
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v.trim())) return 'Only alphabets allowed';
    return null;
  }

  String? _phoneValidator(String? v) {
    if (v == null || v.isEmpty) return 'Mobile number is required';
    if (v.length != 10) return 'Enter valid 10-digit number';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) return 'Must start with 6, 7, 8 or 9';
    return null;
  }

  String? _pinValidator(String? v) {
    if (v == null || v.isEmpty) return 'PIN is required';
    if (v.length != 4) return 'PIN must be 4 digits';
    return null;
  }

  String? _confirmPinValidator(String? v) {
    if (v == null || v.isEmpty) return 'Please confirm PIN';
    if (v != _pinCtrl.text) return 'PINs do not match';
    return null;
  }

  String? _addressValidator(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    if (v.trim().length < 10) return '$field must be at least 10 characters';
    return null;
  }

  // ─── Navigation ───────────────────────────────────────────────────────────
  void _nextStep() {
    FocusScope.of(context).unfocus();
    if (_step < _totalSteps - 1 && !_formKeys[_step].currentState!.validate()) return;
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
      _pageCtrl.animateToPage(_step, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      _submit();
    }
  }

  void _prevStep() {
    FocusScope.of(context).unfocus();
    if (_step > 0) {
      setState(() => _step--);
      _pageCtrl.animateToPage(_step, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  void _submit() async {
    setState(() => _loading = true);
    final phone = _mobileCtrl.text.trim();

    try {
      final exists = await FirebaseService.doesUserExist(phone);
      if (!mounted) return;

      if (exists) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('This number is already registered. Please login.'),
          backgroundColor: AppColors.error,
        ));
        return;
      }

      final data = {
        'name': _nameCtrl.text.trim(),
        'fatherName': _fatherNameCtrl.text.trim(),
        'gotra': _gotraCtrl.text.trim(),
        'caste': _casteCtrl.text.trim(),
        'mobile': phone,
        'tempAddress': _tempAddrCtrl.text.trim(),
        'permAddress': _permAddrCtrl.text.trim(),
        'qualification': _qualCtrl.text.trim(),
        'work': _workCtrl.text.trim(),
        'wifeName': _wifeCtrl.text.trim(),
        'maternalHouse': _maternalCtrl.text.trim(),
        'parentQualification': _parentQualCtrl.text.trim(),
        'parentWork': _parentWorkCtrl.text.trim(),
        'parentWifeName': _parentWifeCtrl.text.trim(),
        'parentMaternalHouse': _parentMaternalCtrl.text.trim(),
        'children': _children.map((c) => {
          'name': c['name']!.text.trim(),
          'qualification': c['qual']!.text.trim(),
          'work': c['work']!.text.trim(),
          'spouseName': c['spouse']!.text.trim(),
          'maternalHouse': c['maternal']!.text.trim(),
        }).toList(),
      };

      await FirebaseService.registerUser(
        data: data,
        pin: _pinCtrl.text.trim(),
        profileImage: _profileImage,
      );

      if (!mounted) return;
      setState(() => _loading = false);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('✅ Registration successful! Please login with your mobile & PIN.'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 3),
      ));
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: ${e.toString()}'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 60, maxWidth: 512);
    if (picked != null) setState(() => _profileImage = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Column(children: [
            _buildTopBar(),
            _buildStepIndicator(),
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [_buildStep1(), _buildStep2(), _buildStep3(), _buildStep4(), _buildStep5()],
              ),
            ),
            _buildNavButtons(),
          ]),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border)),
            child: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(_lang.get('new_registration'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
        Text('${_step + 1}/$_totalSteps', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ]),
    );
  }

  Widget _buildStepIndicator() {
    final labels = [_lang.get('step_personal'), _lang.get('step_address'), _lang.get('step_details'), _lang.get('step_parents'), _lang.get('step_children')];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(children: List.generate(_totalSteps, (i) {
        final done = i < _step;
        final active = i == _step;
        return Expanded(child: Row(children: [
          Expanded(child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300), height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: done || active ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
                color: done || active ? null : AppColors.card,
              ),
            ),
            const SizedBox(height: 6),
            Text(labels[i], style: TextStyle(
              fontSize: 10, fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: active ? AppColors.primary : (done ? AppColors.gold : AppColors.textHint),
            )),
          ])),
          if (i < _totalSteps - 1) const SizedBox(width: 4),
        ]));
      })),
    );
  }

  Widget _buildStep1() {
    return _stepWrapper(
      formKey: _formKeys[0],
      title: _lang.get('personal_info'), subtitle: _lang.get('tell_about'), icon: Icons.person_rounded,
      child: Column(children: [
        _profilePicker(),
        const SizedBox(height: 20),
        _field('${_lang.get('full_name')} *', _nameCtrl, Icons.badge_rounded, hint: _lang.isHindi ? 'आपका पूरा नाम' : 'Your full name',
          validator: (v) => _nameValidator(v, _lang.get('full_name'))),
        _field('${_lang.get('father_name')} *', _fatherNameCtrl, Icons.family_restroom_rounded, hint: _lang.isHindi ? 'पिता का पूरा नाम' : "Father's full name",
          validator: (v) => _nameValidator(v, _lang.get('father_name'))),
        _field('${_lang.get('gotra')} *', _gotraCtrl, Icons.account_tree_rounded, hint: _lang.isHindi ? 'जैसे काश्यप' : 'e.g. Kashyap',
          validator: (v) => _required(v, _lang.get('gotra'))),
        _field('${_lang.get('caste')} *', _casteCtrl, Icons.groups_rounded, hint: _lang.isHindi ? 'आपकी जाति' : 'Your caste',
          validator: (v) => _required(v, _lang.get('caste'))),
        _phoneField(),
        // PIN Fields
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_lang.get('create_pin')} *', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              obscureText: _obscurePin,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, letterSpacing: 8),
              validator: _pinValidator,
              decoration: InputDecoration(
                hintText: '● ● ● ●',
                prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.textHint, size: 18),
                suffixIcon: GestureDetector(
                  onTap: () => setState(() => _obscurePin = !_obscurePin),
                  child: Icon(_obscurePin ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppColors.textHint, size: 18),
                ),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_lang.get('confirm_pin')} *', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _confirmPinCtrl,
              keyboardType: TextInputType.number,
              obscureText: _obscureConfirm,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, letterSpacing: 8),
              validator: _confirmPinValidator,
              decoration: InputDecoration(
                hintText: '● ● ● ●',
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textHint, size: 18),
                suffixIcon: GestureDetector(
                  onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  child: Icon(_obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppColors.textHint, size: 18),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildStep2() {
    return _stepWrapper(
      formKey: _formKeys[1],
      title: _lang.get('address_details'), subtitle: _lang.get('where_find'), icon: Icons.location_on_rounded,
      child: Column(children: [
        _field('${_lang.get('temp_address')} *', _tempAddrCtrl, Icons.home_rounded, hint: _lang.isHindi ? 'वर्तमान पता' : 'Current living address',
          maxLines: 3, validator: (v) => _addressValidator(v, _lang.get('temp_address'))),
        _field('${_lang.get('perm_address')} *', _permAddrCtrl, Icons.location_city_rounded, hint: _lang.isHindi ? 'मूल/स्थायी पता' : 'Native/permanent address',
          maxLines: 3, validator: (v) => _addressValidator(v, _lang.get('perm_address'))),
      ]),
    );
  }

  Widget _buildStep3() {
    return _stepWrapper(
      formKey: _formKeys[2],
      title: _lang.get('your_info'), subtitle: _lang.get('professional_family'), icon: Icons.work_rounded,
      child: Column(children: [
        _field(_lang.get('qualification'), _qualCtrl, Icons.school_rounded, hint: _lang.isHindi ? 'शिक्षा' : 'Highest qualification'),
        _field(_lang.get('occupation'), _workCtrl, Icons.business_center_rounded, hint: _lang.isHindi ? 'नौकरी/व्यापार' : 'Job or business'),
        _field(_lang.get('spouse_name'), _wifeCtrl, Icons.favorite_rounded, hint: _lang.isHindi ? 'पत्नी/पति का नाम' : 'Spouse full name'),
        _field(_lang.get('maternal_house'), _maternalCtrl, Icons.house_rounded, hint: _lang.isHindi ? 'मायका का नाम' : "Wife's maternal house name"),
      ]),
    );
  }

  Widget _buildStep4() {
    return _stepWrapper(
      formKey: _formKeys[3],
      title: _lang.get('parent_details'), subtitle: _lang.get('parent_subtitle'), icon: Icons.supervised_user_circle_rounded,
      child: Column(children: [
        _field(_lang.get('parent_qual'), _parentQualCtrl, Icons.school_outlined, hint: _lang.isHindi ? 'पिता की शिक्षा' : "Father's qualification"),
        _field(_lang.get('parent_work'), _parentWorkCtrl, Icons.work_outline_rounded, hint: _lang.isHindi ? 'पिता का कार्य' : "Father's work/job"),
        _field(_lang.get('mother_name'), _parentWifeCtrl, Icons.woman_rounded, hint: _lang.isHindi ? 'माता का नाम' : "Your mother's full name"),
        _field(_lang.get('mother_maternal'), _parentMaternalCtrl, Icons.home_work_rounded, hint: _lang.isHindi ? 'माता का मायका' : "Mother's mayka name"),
      ]),
    );
  }

  Widget _buildStep5() {
    return _stepWrapper(
      formKey: _formKeys[4],
      title: _lang.get('children_details'), subtitle: _lang.get('children_subtitle'), icon: Icons.child_care_rounded,
      child: Column(children: [
        ..._children.asMap().entries.map((e) => _childCard(e.key, e.value)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _addChild,
          child: Container(
            width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 1.5),
              color: AppColors.primary.withOpacity(0.08),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.add_circle_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(_lang.get('add_child'), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14)),
            ]),
          ),
        ),
        if (_children.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Column(children: [
              Icon(Icons.child_care_rounded, size: 56, color: AppColors.textHint.withOpacity(0.4)),
              const SizedBox(height: 12),
              Text(_lang.get('no_children'), style: const TextStyle(color: AppColors.textHint, fontSize: 14)),
              Text(_lang.get('add_child_hint'),
                style: TextStyle(color: AppColors.textHint, fontSize: 12), textAlign: TextAlign.center),
            ]),
          ),
      ]),
    );
  }

  // ─── Builders ───────────────────────────────────────────────────────────────
  Widget _childCard(int index, Map<String, TextEditingController> ctls) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16), color: AppColors.surface,
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('Child ${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _removeChild(index),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_rounded, color: AppColors.error, size: 18),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        _field("Child's Name", ctls['name']!, Icons.person_outline_rounded, hint: 'Full name'),
        _field('Qualification', ctls['qual']!, Icons.school_outlined, hint: 'Educational qualification'),
        _field('Work / Occupation', ctls['work']!, Icons.work_outline_rounded, hint: 'Job or field'),
        _field('Spouse Name', ctls['spouse']!, Icons.favorite_border_rounded, hint: 'Husband/Wife name'),
        _field('Maternal House (if any)', ctls['maternal']!, Icons.home_outlined, hint: 'Mayka name'),
      ]),
    );
  }

  Widget _stepWrapper({required GlobalKey<FormState> formKey, required String title, required String subtitle, required IconData icon, required Widget child}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Form(
        key: formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ]),
          ]),
          const SizedBox(height: 20),
          child,
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _profilePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Center(child: Stack(children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _profileImage == null ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
            image: _profileImage != null ? DecorationImage(image: FileImage(_profileImage!), fit: BoxFit.cover) : null,
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20, spreadRadius: 2)],
          ),
          child: _profileImage == null ? const Icon(Icons.person_rounded, size: 48, color: Colors.white) : null,
        ),
        Positioned(bottom: 0, right: 0, child: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.gold,
            border: Border.all(color: AppColors.bg, width: 2)),
          child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
        )),
      ])),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon,
      {String hint = '', int maxLines = 1, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl, maxLines: maxLines, validator: validator,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: AppColors.textHint, size: 18)),
        ),
      ]),
    );
  }

  Widget _phoneField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Mobile Number *', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextFormField(
          controller: _mobileCtrl,
          keyboardType: TextInputType.phone,
          validator: _phoneValidator,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: '10-digit mobile number',
            prefixIcon: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('+91', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildNavButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border.withOpacity(0.4))),
      ),
      child: Row(children: [
        if (_step > 0) Expanded(child: OutlinedButton(
          onPressed: _prevStep,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.border),
            foregroundColor: AppColors.textPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(_lang.get('previous'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        )),
        if (_step > 0) const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 5))],
            ),
            child: ElevatedButton(
              onPressed: _loading ? null : _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : Text(
                      _step == _totalSteps - 1 ? _lang.get('submit_register') : _lang.get('next'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ),
      ]),
    );
  }
}
