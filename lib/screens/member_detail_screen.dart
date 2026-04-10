import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MemberDetailScreen extends StatelessWidget {
  final Map<String, dynamic> member;
  const MemberDetailScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    final d = member;
    final picBase64 = d['profilePic'] ?? '';
    final hasPic = picBase64 is String && picBase64.isNotEmpty;
    final children = (d['children'] as List<dynamic>?) ?? [];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: CustomScrollView(slivers: [
          // Custom AppBar with profile pic
          SliverToBoxAdapter(child: Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3D0A00), Color(0xFF1A0500), Color(0xFF0A0300)],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Column(children: [
              Row(children: [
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
                const Text('Member Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ]),
              const SizedBox(height: 24),
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: !hasPic ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
                  image: hasPic
                      ? DecorationImage(image: MemoryImage(base64Decode(picBase64)), fit: BoxFit.cover)
                      : null,
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 24, spreadRadius: 4)],
                ),
                child: !hasPic ? Text(
                  (d['name'] ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white),
                ) : null,
                alignment: Alignment.center,
              ),
              const SizedBox(height: 14),
              Text(d['name'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('S/O ${d['fatherName'] ?? '-'}',
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _badge(d['gotra'] ?? '', Icons.account_tree_rounded),
                const SizedBox(width: 8),
                _badge(d['caste'] ?? '', Icons.groups_rounded),
              ]),
            ]),
          )),

          // Details
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _sectionHeader('Contact & Personal'),
              _tile(Icons.phone_rounded, 'Mobile', '+91 ${d['mobile'] ?? ''}'),
              _tile(Icons.family_restroom_rounded, "Father's Name", d['fatherName'] ?? '-'),
              _tile(Icons.account_tree_rounded, 'Gotra', d['gotra'] ?? '-'),
              _tile(Icons.groups_rounded, 'Caste', d['caste'] ?? '-'),

              _sectionHeader('Address'),
              _tile(Icons.home_rounded, 'Temporary Address', d['tempAddress'] ?? '-'),
              _tile(Icons.location_city_rounded, 'Permanent Address', d['permAddress'] ?? '-'),

              _sectionHeader('Professional Details'),
              _tile(Icons.school_rounded, 'Qualification', _val(d['qualification'])),
              _tile(Icons.work_rounded, 'Occupation', _val(d['work'])),
              _tile(Icons.favorite_rounded, 'Spouse Name', _val(d['wifeName'])),
              _tile(Icons.house_rounded, 'Maternal House', _val(d['maternalHouse'])),

              _sectionHeader("Parent's Details"),
              _tile(Icons.school_outlined, "Parent's Qualification", _val(d['parentQualification'])),
              _tile(Icons.work_outline_rounded, "Parent's Occupation", _val(d['parentWork'])),
              _tile(Icons.woman_rounded, "Mother's Name", _val(d['parentWifeName'])),
              _tile(Icons.home_work_rounded, "Mother's Mayka", _val(d['parentMaternalHouse'])),

              if (children.isNotEmpty) ...[
                _sectionHeader("Children's Details"),
                ...children.asMap().entries.map((e) {
                  final c = e.value as Map<String, dynamic>;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.card,
                      border: Border.all(color: AppColors.border.withOpacity(0.5)),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                          borderRadius: BorderRadius.circular(8)),
                        child: Text('Child ${e.key + 1}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                      const SizedBox(height: 10),
                      _miniTile('Name', c['name'] ?? '-'),
                      _miniTile('Qualification', c['qualification'] ?? '-'),
                      _miniTile('Work', c['work'] ?? '-'),
                      _miniTile('Spouse', c['spouseName'] ?? '-'),
                      _miniTile('Maternal House', c['maternalHouse'] ?? '-'),
                    ]),
                  );
                }),
              ],

              const SizedBox(height: 30),
            ]),
          )),
        ]),
      ),
    );
  }

  String _val(dynamic v) => (v == null || v.toString().trim().isEmpty) ? '-' : v.toString();

  Widget _badge(String text, IconData icon) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.gold),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12, color: AppColors.gold, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _sectionHeader(String t) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary],
              begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gold)),
      ]),
    );
  }

  Widget _tile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), color: AppColors.card,
        border: Border.all(color: AppColors.border.withOpacity(0.4)),
      ),
      child: Row(children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ])),
      ]),
    );
  }

  Widget _miniTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textHint))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
      ]),
    );
  }
}
