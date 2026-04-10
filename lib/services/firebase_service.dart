import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Map<String, dynamic>? _currentUser;
  static Map<String, dynamic>? get currentUser => _currentUser;
  static String? get uid => _currentUser?['docId'];
  static bool get isLoggedIn => _currentUser != null;

  // ─── Session Persistence ──────────────────────────────────────────────────
  static Future<void> _saveSession(String docId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loggedInDocId', docId);
  }

  static Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('loggedInDocId');
  }

  /// Check if user was previously logged in (call on app start)
  static Future<bool> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final docId = prefs.getString('loggedInDocId');
    if (docId != null && docId.isNotEmpty) {
      final doc = await _db.collection('users').doc(docId).get();
      if (doc.exists) {
        _currentUser = doc.data();
        _currentUser!['docId'] = doc.id;
        return true;
      }
    }
    return false;
  }

  // ─── Login with Phone + PIN ───────────────────────────────────────────────
  static Future<Map<String, dynamic>?> login(String phone, String pin) async {
    final snap = await _db.collection('users')
        .where('mobile', isEqualTo: phone)
        .where('pin', isEqualTo: pin)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      _currentUser = snap.docs.first.data();
      _currentUser!['docId'] = snap.docs.first.id;
      await _saveSession(snap.docs.first.id);
      return _currentUser;
    }
    return null;
  }

  // ─── Check if phone already registered ────────────────────────────────────
  static Future<bool> doesUserExist(String phone) async {
    final snap = await _db.collection('users')
        .where('mobile', isEqualTo: phone)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  // ─── Register new user ────────────────────────────────────────────────────
  static Future<void> registerUser({
    required Map<String, dynamic> data,
    required String pin,
    File? profileImage,
  }) async {
    String profilePicBase64 = '';
    if (profileImage != null) {
      final bytes = await profileImage.readAsBytes();
      profilePicBase64 = base64Encode(bytes);
    }

    final userData = {
      ...data,
      'pin': pin,
      'profilePic': profilePicBase64,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _db.collection('users').add(userData);
  }

  // ─── Get user profile ─────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (_currentUser == null) return null;
    final docId = _currentUser!['docId'];
    final doc = await _db.collection('users').doc(docId).get();
    if (doc.exists) {
      _currentUser = doc.data();
      _currentUser!['docId'] = doc.id;
      return _currentUser;
    }
    return null;
  }

  // ─── Get all registered members ───────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getAllMembers({int? limit}) async {
    Query<Map<String, dynamic>> query = _db.collection('users')
        .orderBy('createdAt', descending: true);
    if (limit != null) query = query.limit(limit);

    final snap = await query.get();
    return snap.docs.map((doc) {
      final data = doc.data();
      data['docId'] = doc.id;
      return data;
    }).toList();
  }

  // ─── Get single member by docId ───────────────────────────────────────────
  static Future<Map<String, dynamic>?> getMemberById(String docId) async {
    final doc = await _db.collection('users').doc(docId).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['docId'] = doc.id;
      return data;
    }
    return null;
  }

  // ─── Update user profile ────────────────────────────────────────────────
  static Future<void> updateUserProfile({
    required Map<String, dynamic> data,
    File? profileImage,
  }) async {
    if (_currentUser == null) return;
    final docId = _currentUser!['docId'];

    if (profileImage != null) {
      final bytes = await profileImage.readAsBytes();
      data['profilePic'] = base64Encode(bytes);
    }

    data['updatedAt'] = FieldValue.serverTimestamp();

    await _db.collection('users').doc(docId).update(data);

    // Refresh local cache
    final doc = await _db.collection('users').doc(docId).get();
    if (doc.exists) {
      _currentUser = doc.data();
      _currentUser!['docId'] = doc.id;
    }
  }

  // ─── Sign out ──────────────────────────────────────────────────────────────
  static Future<void> signOut() async {
    await _clearSession();
    _currentUser = null;
  }
}
