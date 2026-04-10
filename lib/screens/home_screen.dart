import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../utils/language_provider.dart';
import 'login_screen.dart';
import 'member_detail_screen.dart';
import 'all_members_screen.dart';
import 'edit_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  final _lang = LanguageProvider();

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
  }

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  void _onLangChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final pages = [const _HomePage(), const _MembersPage(), const _EventsPage(), const _ProfilePage()];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: pages[_navIndex],
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_rounded, 'label': _lang.get('home')},
      {'icon': Icons.people_rounded, 'label': _lang.get('members')},
      {'icon': Icons.event_rounded, 'label': _lang.get('events')},
      {'icon': Icons.person_rounded, 'label': _lang.get('profile')},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border.withOpacity(0.4))),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final selected = _navIndex == i;
              return GestureDetector(
                onTap: () => setState(() => _navIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: selected ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(items[i]['icon'] as IconData, color: selected ? Colors.white : AppColors.textHint, size: 22),
                    const SizedBox(height: 2),
                    Text(items[i]['label'] as String, style: TextStyle(
                      fontSize: 10, fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                      color: selected ? Colors.white : AppColors.textHint,
                    )),
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─── Home Page ───────────────────────────────────────────────────────────────
class _HomePage extends StatefulWidget {
  const _HomePage();
  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  List<Map<String, dynamic>> _recentMembers = [];
  bool _loadingMembers = true;
  int _totalMembers = 0;
  final _lang = LanguageProvider();

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _loadData();
  }

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  void _onLangChange() { if (mounted) setState(() {}); }

  void _loadData() async {
    final all = await FirebaseService.getAllMembers();
    final recent = await FirebaseService.getAllMembers(limit: 4);
    if (mounted) {
      setState(() { _totalMembers = all.length; _recentMembers = recent; _loadingMembers = false; });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return _lang.get('good_morning');
    if (hour < 17) return _lang.get('good_afternoon');
    return _lang.get('good_evening');
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅';
    if (hour < 17) return '☀️';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () async { setState(() => _loadingMembers = true); _loadData(); },
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(child: _buildStats()),
        SliverToBoxAdapter(child: _buildSectionWithAction(_lang.get('community_members'), _lang.get('see_all'), () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AllMembersScreen()));
        })),
        SliverToBoxAdapter(child: _buildMembersSection()),
        SliverToBoxAdapter(child: _buildSectionTitle(_lang.get('community_features'))),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate(_features()),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 1.1),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ]),
    );
  }

  Widget _buildHeader() {
    final userName = FirebaseService.currentUser?['name'] ?? 'Member';
    final greeting = _getGreeting();
    final emoji = _getGreetingEmoji();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF3D0A00), Color(0xFF1A0500), Color(0xFF0A0300)],
            begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$greeting, $userName! $emoji', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(colors: [AppColors.gold, AppColors.primaryLight]).createShader(b),
              child: Text(_lang.get('app_name'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ])),
          // Language Toggle Button
          GestureDetector(
            onTap: () { _lang.toggle(); },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10)],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.translate_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  _lang.isHindi ? 'EN' : 'हि',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 10),
          _buildProfileAvatar(),
        ]),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.primary.withOpacity(0.12),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.notifications_active_rounded, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            const Expanded(child: Text('Annual Samaj Mahotsav 2026 - Indore',
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
              child: const Text('New', style: TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildProfileAvatar() {
    final picBase64 = FirebaseService.currentUser?['profilePic'] ?? '';
    final hasPic = picBase64 is String && picBase64.isNotEmpty;
    return Container(
      width: 50, height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: !hasPic ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
        image: hasPic ? DecorationImage(image: MemoryImage(base64Decode(picBase64)), fit: BoxFit.cover) : null,
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 16)],
      ),
      child: !hasPic ? const Icon(Icons.person_rounded, color: Colors.white, size: 28) : null,
    );
  }

  Widget _buildStats() {
    final stats = [
      {'val': '$_totalMembers', 'label': _lang.get('members'), 'icon': Icons.people_rounded},
      {'val': '${(_totalMembers / 4).ceil()}', 'label': _lang.get('families'), 'icon': Icons.home_rounded},
      {'val': '12', 'label': _lang.get('events'), 'icon': Icons.event_rounded},
      {'val': '25+', 'label': _lang.get('cities'), 'icon': Icons.location_on_rounded},
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(children: stats.map((s) => Expanded(child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(colors: [AppColors.card, AppColors.surface]),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Column(children: [
          Icon(s['icon'] as IconData, color: AppColors.primary, size: 20),
          const SizedBox(height: 4),
          Text(s['val'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          Text(s['label'] as String, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        ]),
      ))).toList()),
    );
  }

  Widget _buildSectionWithAction(String title, String action, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
      child: Row(children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(2),
        )),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const Spacer(),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(action, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildMembersSection() {
    if (_loadingMembers) {
      return const Padding(padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }
    if (_recentMembers.isEmpty) {
      return Padding(padding: const EdgeInsets.all(30),
        child: Center(child: Column(children: [
          Icon(Icons.people_outline_rounded, size: 48, color: AppColors.textHint.withOpacity(0.4)),
          const SizedBox(height: 8),
          Text(_lang.get('no_members'), style: const TextStyle(color: AppColors.textHint, fontSize: 14)),
        ])));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: _recentMembers.map((m) => _HomeMemberCard(member: m,
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => MemberDetailScreen(member: m))))).toList(),
      ),
    );
  }

  Widget _buildSectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
      child: Row(children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(2),
        )),
        const SizedBox(width: 10),
        Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ]),
    );
  }

  List<Widget> _features() {
    final f = [
      {'l': _lang.get('members_directory'), 'i': Icons.people_rounded, 'c1': 0xFF8B0000, 'c2': 0xFFE05C1A},
      {'l': _lang.get('events_functions'), 'i': Icons.celebration_rounded, 'c1': 0xFF1A237E, 'c2': 0xFF1565C0},
      {'l': _lang.get('community_news'), 'i': Icons.newspaper_rounded, 'c1': 0xFF1B5E20, 'c2': 0xFF388E3C},
      {'l': _lang.get('gallery'), 'i': Icons.photo_library_rounded, 'c1': 0xFF4A148C, 'c2': 0xFF7B1FA2},
    ];
    return f.map((x) => _FeatureCard(label: x['l'] as String, icon: x['i'] as IconData,
        color1: Color(x['c1'] as int), color2: Color(x['c2'] as int))).toList();
  }
}

// ─── Home Member Card ────────────────────────────────────────────────────────
class _HomeMemberCard extends StatelessWidget {
  final Map<String, dynamic> member;
  final VoidCallback onTap;
  const _HomeMemberCard({required this.member, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final d = member;
    final picBase64 = d['profilePic'] ?? '';
    final hasPic = picBase64 is String && picBase64.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(colors: [AppColors.card, AppColors.surface]),
          border: Border.all(color: AppColors.border.withOpacity(0.4)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: !hasPic ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
              image: hasPic ? DecorationImage(image: MemoryImage(base64Decode(picBase64)), fit: BoxFit.cover) : null,
            ),
            alignment: Alignment.center,
            child: !hasPic ? Text((d['name'] ?? 'U')[0].toUpperCase(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)) : null,
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d['name'] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text('S/O ${d['fatherName'] ?? '-'}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.location_on_rounded, size: 11, color: AppColors.textHint),
              const SizedBox(width: 3),
              Expanded(child: Text((d['permAddress'] ?? d['tempAddress'] ?? '-'),
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
          ])),
          Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Text(d['gotra'] ?? '', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.gold)),
            ),
            const SizedBox(height: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20),
          ]),
        ]),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String label; final IconData icon; final Color color1, color2;
  const _FeatureCard({required this.label, required this.icon, required this.color1, required this.color2});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: [color1, color2], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: color2.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Stack(children: [
        Positioned(top: -20, right: -20, child: Container(width: 80, height: 80,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)))),
        Padding(padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
            Container(padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: Colors.white, size: 24)),
            const Spacer(),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3)),
          ])),
      ]),
    );
  }
}

// ─── Members Tab ─────────────────────────────────────────────────────────────
class _MembersPage extends StatelessWidget {
  const _MembersPage();
  @override
  Widget build(BuildContext context) => const AllMembersScreen();
}

// ─── Events Tab ──────────────────────────────────────────────────────────────
class _EventsPage extends StatelessWidget {
  const _EventsPage();
  @override
  Widget build(BuildContext context) {
    final lang = LanguageProvider();
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20)]),
        child: const Icon(Icons.event_rounded, size: 48, color: Colors.white)),
      const SizedBox(height: 20),
      Text(lang.get('events'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      Text(lang.get('coming_soon'), style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
    ]));
  }
}

// ─── Profile Tab ─────────────────────────────────────────────────────────────
class _ProfilePage extends StatefulWidget {
  const _ProfilePage();
  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  Map<String, dynamic>? _userData;
  bool _loading = true;
  final _lang = LanguageProvider();

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _loadProfile();
  }

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  void _onLangChange() { if (mounted) setState(() {}); }

  void _loadProfile() async {
    if (FirebaseService.isLoggedIn) {
      final data = await FirebaseService.getUserProfile();
      if (mounted) setState(() { _userData = data; _loading = false; });
    } else {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _logout() async {
    await FirebaseService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    if (_userData == null) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline_rounded, size: 64, color: AppColors.textHint),
        const SizedBox(height: 16),
        const Text('Profile not found', style: TextStyle(fontSize: 18, color: AppColors.textPrimary)),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _logout, child: Text(_lang.get('logout'))),
      ]));
    }

    final d = _userData!;
    final picBase64 = d['profilePic'] ?? '';
    final hasPic = picBase64 is String && picBase64.isNotEmpty;
    final children = (d['children'] as List<dynamic>?) ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      child: Column(children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: !hasPic ? const LinearGradient(colors: [AppColors.maroon, AppColors.primary]) : null,
            image: hasPic ? DecorationImage(image: MemoryImage(base64Decode(picBase64)), fit: BoxFit.cover) : null,
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20)],
          ),
          child: !hasPic ? const Icon(Icons.person_rounded, size: 48, color: Colors.white) : null,
        ),
        const SizedBox(height: 14),
        Text(d['name'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        Text(d['gotra'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity, height: 44,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => EditProfileScreen(userData: d)));
                if (result == true) _loadProfile();
              },
              icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
              label: Text(_lang.get('edit_profile'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        _sectionHeader(_lang.get('personal_info')),
        _tile(Icons.phone_rounded, _lang.get('mobile_number'), '+91 ${d['mobile'] ?? ''}'),
        _tile(Icons.family_restroom_rounded, _lang.get('father_name'), d['fatherName'] ?? ''),
        _tile(Icons.groups_rounded, _lang.get('caste'), d['caste'] ?? ''),
        _tile(Icons.account_tree_rounded, _lang.get('gotra'), d['gotra'] ?? ''),

        _sectionHeader(_lang.get('address')),
        _tile(Icons.home_rounded, _lang.get('temp_address'), d['tempAddress'] ?? ''),
        _tile(Icons.location_city_rounded, _lang.get('perm_address'), d['permAddress'] ?? ''),

        _sectionHeader(_lang.get('professional_details')),
        _tile(Icons.school_rounded, _lang.get('qualification'), _val(d['qualification'])),
        _tile(Icons.work_rounded, _lang.get('occupation'), _val(d['work'])),
        _tile(Icons.favorite_rounded, _lang.get('spouse_name'), _val(d['wifeName'])),
        _tile(Icons.house_rounded, _lang.get('maternal_house'), _val(d['maternalHouse'])),

        _sectionHeader(_lang.get('parent_details')),
        _tile(Icons.school_outlined, _lang.get('parent_qual'), _val(d['parentQualification'])),
        _tile(Icons.work_outline_rounded, _lang.get('parent_work'), _val(d['parentWork'])),
        _tile(Icons.woman_rounded, _lang.get('mother_name'), _val(d['parentWifeName'])),
        _tile(Icons.home_work_rounded, _lang.get('mother_maternal'), _val(d['parentMaternalHouse'])),

        if (children.isNotEmpty) ...[
          _sectionHeader(_lang.get('children_details')),
          ...children.asMap().entries.map((e) {
            final c = e.value as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14), color: AppColors.card,
                border: Border.all(color: AppColors.border.withOpacity(0.5)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary]),
                    borderRadius: BorderRadius.circular(8)),
                  child: Text('${_lang.isHindi ? 'बच्चा' : 'Child'} ${e.key + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
                const SizedBox(height: 10),
                _miniTile(_lang.get('full_name'), c['name'] ?? '-'),
                _miniTile(_lang.get('qualification'), c['qualification'] ?? '-'),
                _miniTile(_lang.get('occupation'), c['work'] ?? '-'),
                _miniTile(_lang.get('spouse_name'), c['spouseName'] ?? '-'),
                _miniTile(_lang.get('maternal_house'), c['maternalHouse'] ?? '-'),
              ]),
            );
          }),
        ],

        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity, height: 50,
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: Text(_lang.get('logout'), style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.error),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ]),
    );
  }

  String _val(dynamic v) => (v == null || v.toString().trim().isEmpty) ? '-' : v.toString();

  Widget _sectionHeader(String t) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.maroon, AppColors.primary], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gold)),
      ]),
    );
  }

  Widget _tile(IconData icon, String label, String value) {
    if (value.isEmpty) value = '-';
    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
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
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textHint))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
      ]),
    );
  }
}
