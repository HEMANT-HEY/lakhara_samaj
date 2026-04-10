import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfileScreen({super.key, required this.userData});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  File? _newProfileImage;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _fatherNameCtrl;
  late final TextEditingController _gotraCtrl;
  late final TextEditingController _casteCtrl;
  late final TextEditingController _tempAddrCtrl;
  late final TextEditingController _permAddrCtrl;
  late final TextEditingController _qualCtrl;
  late final TextEditingController _workCtrl;
  late final TextEditingController _wifeCtrl;
  late final TextEditingController _maternalCtrl;
  late final TextEditingController _parentQualCtrl;
  late final TextEditingController _parentWorkCtrl;
  late final TextEditingController _parentWifeCtrl;
  late final TextEditingController _parentMaternalCtrl;

  // Children controllers
  List<Map<String, TextEditingController>> _childrenCtrls = [];

  @override
  void initState() {
    super.initState();
    final d = widget.userData;
    _nameCtrl = TextEditingController(text: d['name'] ?? '');
    _fatherNameCtrl = TextEditingController(text: d['fatherName'] ?? '');
    _gotraCtrl = TextEditingController(text: d['gotra'] ?? '');
    _casteCtrl = TextEditingController(text: d['caste'] ?? '');
    _tempAddrCtrl = TextEditingController(text: d['tempAddress'] ?? '');
    _permAddrCtrl = TextEditingController(text: d['permAddress'] ?? '');
    _qualCtrl = TextEditingController(text: d['qualification'] ?? '');
    _workCtrl = TextEditingController(text: d['work'] ?? '');
    _wifeCtrl = TextEditingController(text: d['wifeName'] ?? '');
    _maternalCtrl = TextEditingController(text: d['maternalHouse'] ?? '');
    _parentQualCtrl = TextEditingController(text: d['parentQualification'] ?? '');
    _parentWorkCtrl = TextEditingController(text: d['parentWork'] ?? '');
    _parentWifeCtrl = TextEditingController(text: d['parentWifeName'] ?? '');
    _parentMaternalCtrl = TextEditingController(text: d['parentMaternalHouse'] ?? '');

    // Load existing children
    final existingChildren = (d['children'] as List<dynamic>?) ?? [];
    for (final c in existingChildren) {
      final m = c as Map<String, dynamic>;
      _childrenCtrls.add({
        'name': TextEditingController(text: m['name'] ?? ''),
        'qual': TextEditingController(text: m['qualification'] ?? ''),
        'work': TextEditingController(text: m['work'] ?? ''),
        'spouse': TextEditingController(text: m['spouseName'] ?? ''),
        'maternal': TextEditingController(text: m['maternalHouse'] ?? ''),
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _fatherNameCtrl.dispose(); _gotraCtrl.dispose(); _casteCtrl.dispose();
    _tempAddrCtrl.dispose(); _permAddrCtrl.dispose();
    _qualCtrl.dispose(); _workCtrl.dispose(); _wifeCtrl.dispose(); _maternalCtrl.dispose();
    _parentQualCtrl.dispose(); _parentWorkCtrl.dispose(); _parentWifeCtrl.dispose(); _parentMaternalCtrl.dispose();
    for (final c in _childrenCtrls) c.values.forEach((v) => v.dispose());
    super.dispose();
  }

  void _addChild() {
    setState(() => _childrenCtrls.add({
      'name': TextEditingController(), 'qual': TextEditingController(),
      'work': TextEditingController(), 'spouse': TextEditingController(),
      'maternal': TextEditingController(),
    }));
  }

  void _removeChild(int i) {
    _childrenCtrls[i].values.forEach((v) => v.dispose());
    setState(() => _childrenCtrls.removeAt(i));
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 60, maxWidth: 512);
    if (picked != null) setState(() => _newProfileImage = File(picked.path));
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final data = {
        'name': _nameCtrl.text.trim(),
        'fatherName': _fatherNameCtrl.text.trim(),
        'gotra': _gotraCtrl.text.trim(),
        'caste': _casteCtrl.text.trim(),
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
        'children': _childrenCtrls.map((c) => {
          'name': c['name']!.text.trim(),
          'qualification': c['qual']!.text.trim(),
          'work': c['work']!.text.trim(),
          'spouseName': c['spouse']!.text.trim(),
          'maternalHouse': c['maternal']!.text.trim(),
        }).toList(),
      };

      await FirebaseService.updateUserProfile(data: data, profileImage: _newProfileImage);

      if (!mounted) return;
      setState(() => _loading = false);
      Navigator.pop(context, true); // return true = updated
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('✅ Profile updated successfully!'),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: ${e.toString()}'), backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final picBase64 = widget.userData['profilePic'] ?? '';
    final hasPic = _newProfileImage != null || (picBase64 is String && picBase64.isNotEmpty);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Column(children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border)),
                    child: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 18)),
                ),
                const SizedBox(width: 12),
                const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ]),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // Profile Pic
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Center(child: Stack(children: [
                        Container(
                          width: 100, height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: !hasPic ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
                            image: _newProfileImage != null
                                ? DecorationImage(image: FileImage(_newProfileImage!), fit: BoxFit.cover)
                                : (picBase64 is String && picBase64.isNotEmpty)
                                    ? DecorationImage(image: MemoryImage(base64Decode(picBase64)), fit: BoxFit.cover)
                                    : null,
                            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20)],
                          ),
                          child: !hasPic ? const Icon(Icons.person_rounded, size: 48, color: Colors.white) : null,
                        ),
                        Positioned(bottom: 0, right: 0, child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.gold,
                            border: Border.all(color: AppColors.bg, width: 2)),
                          child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                        )),
                      ])),
                    ),
                    const SizedBox(height: 20),

                    _section('Personal Information', Icons.person_rounded),
                    _field('Full Name *', _nameCtrl, Icons.badge_rounded, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Name is required';
                      if (v.trim().length < 3) return 'Min 3 characters';
                      return null;
                    }),
                    _field("Father's Name *", _fatherNameCtrl, Icons.family_restroom_rounded, validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Father's name required";
                      return null;
                    }),
                    _field('Gotra *', _gotraCtrl, Icons.account_tree_rounded, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Gotra is required';
                      return null;
                    }),
                    _field('Caste *', _casteCtrl, Icons.groups_rounded, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Caste is required';
                      return null;
                    }),

                    _section('Address', Icons.location_on_rounded),
                    _field('Temporary Address *', _tempAddrCtrl, Icons.home_rounded, maxLines: 2, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Address required';
                      return null;
                    }),
                    _field('Permanent Address *', _permAddrCtrl, Icons.location_city_rounded, maxLines: 2, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Address required';
                      return null;
                    }),

                    _section('Professional Details', Icons.work_rounded),
                    _field('Qualification', _qualCtrl, Icons.school_rounded),
                    _field('Occupation / Work', _workCtrl, Icons.business_center_rounded),
                    _field('Spouse Name', _wifeCtrl, Icons.favorite_rounded),
                    _field('Maternal House', _maternalCtrl, Icons.house_rounded),

                    _section("Parent's Details", Icons.supervised_user_circle_rounded),
                    _field("Parent's Qualification", _parentQualCtrl, Icons.school_outlined),
                    _field("Parent's Occupation", _parentWorkCtrl, Icons.work_outline_rounded),
                    _field("Mother's Name", _parentWifeCtrl, Icons.woman_rounded),
                    _field("Mother's Maternal House", _parentMaternalCtrl, Icons.home_work_rounded),

                    _section("Children's Details", Icons.child_care_rounded),
                    ..._childrenCtrls.asMap().entries.map((e) => _childCard(e.key, e.value)),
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
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.add_circle_rounded, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text('Add Child', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ]),
                ),
              ),
            ),

            // Save Button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border.withOpacity(0.4))),
              ),
              child: SizedBox(
                width: double.infinity, height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _save,
                    icon: _loading ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : const Icon(Icons.save_rounded, color: Colors.white),
                    label: Text(_loading ? 'Saving...' : 'Save Changes',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _section(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white, size: 18)),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gold)),
      ]),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon,
      {int maxLines = 1, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl, maxLines: maxLines, validator: validator,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.textHint, size: 18),
        ),
      ),
    );
  }

  Widget _childCard(int index, Map<String, TextEditingController> ctls) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14), color: AppColors.surface,
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
              borderRadius: BorderRadius.circular(8)),
            child: Text('Child ${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _removeChild(index),
            child: Container(padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_rounded, color: AppColors.error, size: 18)),
          ),
        ]),
        const SizedBox(height: 10),
        _field("Child's Name", ctls['name']!, Icons.person_outline_rounded),
        _field('Qualification', ctls['qual']!, Icons.school_outlined),
        _field('Work', ctls['work']!, Icons.work_outline_rounded),
        _field('Spouse Name', ctls['spouse']!, Icons.favorite_border_rounded),
        _field('Maternal House', ctls['maternal']!, Icons.home_outlined),
      ]),
    );
  }
}
