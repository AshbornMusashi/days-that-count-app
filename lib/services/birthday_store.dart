import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/date_helpers.dart';
import '../models/birthday.dart';

/// Birthdays stored in Firestore at users/{uid}/birthdays, updated live.
class BirthdayStore extends ChangeNotifier {
  List<Birthday> _items = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _uid;
  bool loading = true;
  String? error;

  List<Birthday> get all => List.unmodifiable(_items);

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _uid;
    if (uid == null) throw StateError('Not signed in');
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('birthdays');
  }

  /// Start listening to this user's birthdays.
  void listen(String uid) {
    if (_uid == uid) return;
    _sub?.cancel();
    _uid = uid;
    _items = [];
    loading = true;
    error = null;
    notifyListeners();
    _sub = _col.snapshots().listen(
      (snap) {
        _items = snap.docs.map(Birthday.fromDoc).toList();
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('[store] listen error: $e');
        loading = false;
        error =
            "We couldn't load your birthdays. Check your connection and try again.";
        notifyListeners();
      },
    );
  }

  /// Stop listening (used on log out).
  void stop() {
    _sub?.cancel();
    _sub = null;
    _uid = null;
    _items = [];
    loading = true;
    error = null;
    notifyListeners();
  }

  void retry() {
    final uid = _uid;
    if (uid == null) return;
    _uid = null;
    listen(uid);
  }

  /// Completes once the first load (or load error) has finished.
  Future<void> whenLoaded() async {
    if (!loading) return;
    final c = Completer<void>();
    void check() {
      if (!loading && !c.isCompleted) {
        removeListener(check);
        c.complete();
      }
    }

    addListener(check);
    await c.future;
  }

  Birthday? byId(String id) {
    for (final b in _items) {
      if (b.id == id) return b;
    }
    return null;
  }

  List<Birthday> sortedUpcoming() {
    final today = dateOnly(DateTime.now());
    final list = [..._items];
    list.sort((a, b) => a.daysUntil(today).compareTo(b.daysUntil(today)));
    return list;
  }

  bool exists(String name, int day, int month, {String? ignoreId}) {
    final n = name.trim().toLowerCase();
    return _items.any((b) =>
        b.id != ignoreId &&
        b.name.trim().toLowerCase() == n &&
        b.day == day &&
        b.month == month);
  }

  Future<void> add(Birthday b) async {
    await _col.add({...b.toMap(), 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> update(Birthday b) async {
    await _col.doc(b.id).update({
      'name': b.name,
      'day': b.day,
      'month': b.month,
      'notes': b.notes ?? FieldValue.delete(),
    });
  }

  Future<void> remove(String id) async {
    await _col.doc(id).delete();
  }
}

final store = BirthdayStore();
