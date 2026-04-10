import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import 'member_detail_screen.dart';

class AllMembersScreen extends StatefulWidget {
  const AllMembersScreen({super.key});
  @override
  State<AllMembersScreen> createState() => _AllMembersScreenState();
}

class _AllMembersScreenState extends State<AllMembersScreen> {
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadMembers() async {
    final members = await FirebaseService.getAllMembers();
    if (mounted) setState(() { _members = members; _filtered = members; _loading = false; });
  }

  void _search(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      _filtered = q.isEmpty
          ? _members
          : _members.where((m) {
              final name = (m['name'] ?? '').toString().toLowerCase();
              final father = (m['fatherName'] ?? '').toString().toLowerCase();
              final gotra = (m['gotra'] ?? '').toString().toLowerCase();
              final address = (m['permAddress'] ?? '').toString().toLowerCase();
              return name.contains(q) || father.contains(q) || gotra.contains(q) || address.contains(q);
            }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border)),
                    child: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('All Members', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const Spacer(),
                Text('${_filtered.length} members', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ]),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: TextFormField(
                controller: _searchCtrl,
                onChanged: _search,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search by name, gotra, address...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint, size: 20),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () { _searchCtrl.clear(); _search(''); },
                          child: const Icon(Icons.close_rounded, color: AppColors.textHint, size: 18))
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Member List
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : _filtered.isEmpty
                      ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.search_off_rounded, size: 64, color: AppColors.textHint.withOpacity(0.4)),
                          const SizedBox(height: 12),
                          const Text('No members found', style: TextStyle(color: AppColors.textHint, fontSize: 16)),
                        ]))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _MemberCard(
                            member: _filtered[i],
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => MemberDetailScreen(member: _filtered[i]),
                            )),
                          ),
                        ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final Map<String, dynamic> member;
  final VoidCallback onTap;
  const _MemberCard({required this.member, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final d = member;
    final picBase64 = d['profilePic'] ?? '';
    final hasPic = picBase64 is String && picBase64.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(colors: [AppColors.card, AppColors.surface]),
          border: Border.all(color: AppColors.border.withOpacity(0.4)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          // Profile Pic
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: !hasPic ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
              image: hasPic ? DecorationImage(image: MemoryImage(base64Decode(picBase64)), fit: BoxFit.cover) : null,
            ),
            alignment: Alignment.center,
            child: !hasPic ? Text(
              (d['name'] ?? 'U')[0].toUpperCase(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
            ) : null,
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d['name'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 3),
            Text('S/O ${d['fatherName'] ?? '-'}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.location_on_rounded, size: 12, color: AppColors.textHint),
              const SizedBox(width: 4),
              Expanded(child: Text(
                _shortAddress(d['permAddress'] ?? d['tempAddress'] ?? '-'),
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                maxLines: 1, overflow: TextOverflow.ellipsis,
              )),
            ]),
          ])),

          // Gotra badge + arrow
          Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Text(d['gotra'] ?? '', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.gold)),
            ),
            const SizedBox(height: 8),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20),
          ]),
        ]),
      ),
    );
  }

  String _shortAddress(String addr) {
    if (addr.length > 35) return '${addr.substring(0, 35)}...';
    return addr;
  }
}
