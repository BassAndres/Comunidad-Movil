import 'package:cloud_firestore/cloud_firestore.dart';

class RutaReport {
  final String id;
  final String rutaId;
  final String descripcion;
  final GeoPoint ubicacion;
  final DateTime timestamp;
  final String userId;

  const RutaReport({
    required this.id,
    required this.rutaId,
    required this.descripcion,
    required this.ubicacion,
    required this.timestamp,
    required this.userId,
  });

  factory RutaReport.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RutaReport(
      id: doc.id,
      rutaId: data['rutaId'] as String,
      descripcion: data['descripcion'] as String,
      ubicacion: data['ubicacion'] as GeoPoint,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      userId: data['userId'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'rutaId': rutaId,
        'descripcion': descripcion,
        'ubicacion': ubicacion,
        'timestamp': Timestamp.fromDate(timestamp),
        'userId': userId,
      };
}
