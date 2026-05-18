import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ruta_report.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reportsRef =>
      _db.collection('ruta_reports');

  Future<void> addReport(RutaReport report) async {
    await _reportsRef.doc(report.id).set(report.toFirestore());
  }

  Stream<List<RutaReport>> watchReports() {
    return _reportsRef
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(RutaReport.fromFirestore).toList());
  }
}
