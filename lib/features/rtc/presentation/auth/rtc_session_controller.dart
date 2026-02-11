import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../domain/models/rtc_user_role.dart';

class RtcSessionController extends ChangeNotifier {
  RtcSessionController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? _user;
  RtcUserRole? _role;
  bool _loading = false;
  String? _error;

  User? get user => _user;
  RtcUserRole? get role => _role;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _role != null;

  Future<void> signIn({required String email, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      _user = credential.user;
      _role = await _fetchRole(_user!.uid);
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Unable to login.';
      _user = null;
      _role = null;
    } catch (_) {
      _error = 'Something went wrong while logging in.';
      _user = null;
      _role = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _user = null;
    _role = null;
    _error = null;
    notifyListeners();
  }

  Future<RtcUserRole> _fetchRole(String uid) async {
    final doc = await _firestore.collection('rtc_users').doc(uid).get();
    final data = doc.data();
    if (data == null || data['role'] == null) {
      throw StateError('No RTC role mapped for this user.');
    }

    return RtcUserRole.values.byName(data['role'] as String);
  }
}
