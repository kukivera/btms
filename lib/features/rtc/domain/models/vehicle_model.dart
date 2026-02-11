import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleModel {
  const VehicleModel({
    required this.plateNumber,
    required this.chassisNo,
    required this.engineNo,
    required this.make,
    required this.model,
    required this.yearOfMake,
    required this.bodyType,
    required this.powerSource,
    required this.usePurpose,
    required this.createdAt,
    required this.createdBy,
  });

  final String plateNumber;
  final String chassisNo;
  final String engineNo;
  final String make;
  final String model;
  final int yearOfMake;
  final String bodyType;
  final PowerSource powerSource;
  final String usePurpose;
  final DateTime createdAt;
  final String createdBy;

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      plateNumber: map['plateNumber'] as String,
      chassisNo: map['chassisNo'] as String,
      engineNo: map['engineNo'] as String,
      make: map['make'] as String,
      model: map['model'] as String,
      yearOfMake: (map['yearOfMake'] as num).toInt(),
      bodyType: map['bodyType'] as String,
      powerSource: PowerSource.values.byName(map['powerSource'] as String),
      usePurpose: map['usePurpose'] as String,
      createdAt: _parseDate(map['createdAt']),
      createdBy: map['createdBy'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'plateNumber': plateNumber,
      'chassisNo': chassisNo,
      'engineNo': engineNo,
      'make': make,
      'model': model,
      'yearOfMake': yearOfMake,
      'bodyType': bodyType,
      'powerSource': powerSource.name,
      'usePurpose': usePurpose,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
    };
  }

  VehicleModel copyWith({
    String? plateNumber,
    String? chassisNo,
    String? engineNo,
    String? make,
    String? model,
    int? yearOfMake,
    String? bodyType,
    PowerSource? powerSource,
    String? usePurpose,
    DateTime? createdAt,
    String? createdBy,
  }) {
    return VehicleModel(
      plateNumber: plateNumber ?? this.plateNumber,
      chassisNo: chassisNo ?? this.chassisNo,
      engineNo: engineNo ?? this.engineNo,
      make: make ?? this.make,
      model: model ?? this.model,
      yearOfMake: yearOfMake ?? this.yearOfMake,
      bodyType: bodyType ?? this.bodyType,
      powerSource: powerSource ?? this.powerSource,
      usePurpose: usePurpose ?? this.usePurpose,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.parse(value as String);
  }
}

enum PowerSource { normal, electric, hybrid }
