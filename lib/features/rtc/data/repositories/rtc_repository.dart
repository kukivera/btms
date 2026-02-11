import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/claim_model.dart';
import '../../domain/models/vehicle_model.dart';

class RtcRepository {
  RtcRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _vehicles =>
      _firestore.collection('rtc_vehicles');

  DocumentReference<Map<String, dynamic>> _claimDoc({
    required String vehiclePlate,
    required String claimId,
  }) {
    return _vehicles.doc(vehiclePlate).collection('claims').doc(claimId);
  }

  Future<void> createOrUpdateVehicle(VehicleModel vehicle) async {
    await _vehicles.doc(vehicle.plateNumber).set(vehicle.toMap(), SetOptions(merge: true));
  }

  Future<void> createClaim(ClaimModel claim) async {
    await _claimDoc(vehiclePlate: claim.vehiclePlate, claimId: claim.claimId).set(claim.toMap());
  }

  Future<void> updateClaim(ClaimModel claim) async {
    await _claimDoc(vehiclePlate: claim.vehiclePlate, claimId: claim.claimId)
        .set(claim.toMap(), SetOptions(merge: true));
  }

  Stream<List<ClaimModel>> watchClaimsByVehicle(String plateNumber) {
    return _vehicles
        .doc(plateNumber)
        .collection('claims')
        .orderBy('dateOfAccident', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ClaimModel.fromMap(doc.data()))
              .toList(growable: false),
        );
  }

  Future<ClaimModel?> getClaim({
    required String vehiclePlate,
    required String claimId,
  }) async {
    final doc = await _claimDoc(vehiclePlate: vehiclePlate, claimId: claimId).get();
    if (!doc.exists) {
      return null;
    }
    return ClaimModel.fromMap(doc.data()!);
  }
}
