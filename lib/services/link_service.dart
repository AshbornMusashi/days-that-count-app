import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'birthday_store.dart';

// Sharing links (Firestore: links/{token} and links/{token}/submissions)

class LinkService {
  // The public page that people open.
  static const baseUrl = 'https://ashbornmusashi.github.io/DaysThatCount/';

  static String urlFor(String token) => '$baseUrl?t=$token';

  static String _newToken() {
    final r = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(32, (_) => chars[r.nextInt(chars.length)]).join();
  }

  /// Returns the user's active link, creating one if there isn't any.
  static Future<String> getOrCreateActiveToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Not signed in');
    final db = FirebaseFirestore.instance;

    final existing = await db
        .collection('links')
        .where('ownerId', isEqualTo: user.uid)
        .where('active', isEqualTo: true)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return existing.docs.first.id;

    final token = _newToken();
    final name = (user.displayName ?? '').trim();
    await db.collection('links').doc(token).set({
      'ownerId': user.uid,
      'ownerName': name.isEmpty ? 'a friend' : name,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return token;
  }

  static Future<void> deactivate(String token) async {
    await FirebaseFirestore.instance
        .collection('links')
        .doc(token)
        .update({'active': false});
  }
}

/// Watches the user's links. Anything people submit through them is moved
/// into the user's birthdays automatically.
class LinkImporter {
  String? _uid;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _linksSub;
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _subs = {};
  final Set<String> _busy = {};
  final Set<String> _recent = {};

  void start(String uid) {
    if (_uid == uid) return;
    stop();
    _uid = uid;
    debugPrint('[importer] started for $uid');
    _linksSub = FirebaseFirestore.instance
        .collection('links')
        .where('ownerId', isEqualTo: uid)
        .snapshots()
        .listen((snap) {
      debugPrint('[importer] your links: ${snap.docs.length}');
      for (final doc in snap.docs) {
        if (_subs.containsKey(doc.id)) continue;
        _subs[doc.id] =
            doc.reference.collection('submissions').snapshots().listen(
          (subSnap) {
            debugPrint(
                '[importer] submissions waiting on ${doc.id}: ${subSnap.docs.length}');
            for (final sub in subSnap.docs) {
              _import(uid, sub);
            }
          },
          onError: (e) => debugPrint('[importer] submissions error: $e'),
        );
      }
    }, onError: (e) => debugPrint('[importer] links error: $e'));
  }

  void stop() {
    _linksSub?.cancel();
    _linksSub = null;
    for (final sub in _subs.values) {
      sub.cancel();
    }
    _subs.clear();
    _busy.clear();
    _recent.clear();
    _uid = null;
  }

  Future<void> _import(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> sub,
  ) async {
    final path = sub.reference.path;
    if (!_busy.add(path)) return;
    String? key;
    try {
      await store.whenLoaded();
      if (_uid != uid) return;

      final d = sub.data();
      debugPrint('[importer] importing: $d');
      final name = ((d['name'] as String?) ?? '').trim();
      final day = (d['day'] as num?)?.toInt() ?? 0;
      final month = (d['month'] as num?)?.toInt() ?? 0;
      key = '${name.toLowerCase()}|$day|$month';

      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      if (name.isNotEmpty &&
          !store.exists(name, day, month) &&
          _recent.add(key)) {
        final ref =
            db.collection('users').doc(uid).collection('birthdays').doc();
        batch.set(ref, {
          'name': name,
          'day': day,
          'month': month,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      batch.delete(sub.reference);
      await batch.commit();
      debugPrint('[importer] imported OK: $name $day/$month');
    } catch (e) {
      debugPrint('[importer] import FAILED: $e');
      // Leave it in place; we'll try again next time the app opens.
    } finally {
      if (key != null) _recent.remove(key);
      _busy.remove(path);
    }
  }
}

final importer = LinkImporter();
