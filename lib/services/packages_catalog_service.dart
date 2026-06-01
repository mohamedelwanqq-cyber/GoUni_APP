import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/gouni_packages.dart';

/// Loads packages from Firestore `app_packages` with fallback to built-in catalog.
class PackagesCatalogService {
  PackagesCatalogService._();
  static final PackagesCatalogService instance = PackagesCatalogService._();

  final _db = FirebaseFirestore.instance;

  Stream<List<GoUniPackage>> watchPackages() {
    return _db.collection('app_packages').orderBy('sortOrder').snapshots().map((snap) {
      if (snap.docs.isEmpty) return GoUniPackages.all;
      final list = <GoUniPackage>[];
      for (final doc in snap.docs) {
        final p = GoUniPackage.fromFirestore(doc.id, doc.data());
        if (p != null) list.add(p);
      }
      return list.isEmpty ? GoUniPackages.all : list;
    });
  }

  Future<void> seedDefaultsIfEmpty() async {
    final snap = await _db.collection('app_packages').limit(1).get();
    if (snap.docs.isNotEmpty) return;
    final batch = _db.batch();
    var order = 0;
    for (final p in GoUniPackages.all) {
      final ref = _db.collection('app_packages').doc(p.id.name);
      batch.set(ref, p.toFirestoreMap(sortOrder: order++));
    }
    await batch.commit();
  }

  Future<void> upsertPackage(GoUniPackage package, {required int sortOrder}) async {
    await _db.collection('app_packages').doc(package.id.name).set(
          package.toFirestoreMap(sortOrder: sortOrder),
          SetOptions(merge: true),
        );
  }
}
