import 'package:cloud_firestore/cloud_firestore.dart';

enum AssessmentType { damage, dealer }

enum ClaimWorkflowStatus {
  intakeCreated,
  assignedToPrincipalEngineer,
  assignedToEngineer,
  triageSeverityConfirmed,
  severeSurveyCompleted,
  normalTowCompleted,
  preparedByMechanic,
  preparationConfirmedByEngineer,
  amharicReportDrafted,
  principalEngineerApproved,
  sentToDistrict,
  englishEstimation,
  dealerRequestedByDistrict,
  dealerAssessmentConfirmed,
  dealerInvoiceSubmitted,
  dealerAdjustmentRequested,
  dealerInvoiceApproved,
  completed,
}

class ClaimModel {
  const ClaimModel({
    required this.claimId,
    required this.vehiclePlate,
    required this.insuredName,
    required this.claimNumber,
    required this.district,
    required this.dateOfAccident,
    required this.typeOfAccident,
    required this.location,
    required this.sumInsured,
    required this.excess,
    required this.description,
    required this.assessmentType,
    required this.status,
    required this.requestedBy,
    required this.hasPictures,
    required this.hasInvestigatorReport,
    this.sentToDistrictAt,
    this.customerConfirmedAt,
    this.assignedPrincipalEngineerId,
    this.assignedEngineerId,
    this.isSevere,
    this.severityConfirmed,
    this.preparedConfirmed,
  });

  final String claimId;
  final String vehiclePlate;
  final String insuredName;
  final String claimNumber;
  final String district;
  final DateTime dateOfAccident;
  final String typeOfAccident;
  final String location;
  final double sumInsured;
  final double excess;
  final String description;
  final AssessmentType assessmentType;
  final ClaimWorkflowStatus status;
  final String requestedBy;
  final bool hasPictures;
  final bool hasInvestigatorReport;
  final DateTime? sentToDistrictAt;
  final DateTime? customerConfirmedAt;
  final String? assignedPrincipalEngineerId;
  final String? assignedEngineerId;
  final bool? isSevere;
  final bool severityConfirmed;
  final bool preparedConfirmed;

  factory ClaimModel.fromMap(Map<String, dynamic> map) {
    return ClaimModel(
      claimId: map['claimId'] as String,
      vehiclePlate: map['vehiclePlate'] as String,
      insuredName: map['insuredName'] as String,
      claimNumber: map['claimNumber'] as String,
      district: map['district'] as String,
      dateOfAccident: _parseDate(map['dateOfAccident']),
      typeOfAccident: map['typeOfAccident'] as String,
      location: map['location'] as String,
      sumInsured: (map['sumInsured'] as num).toDouble(),
      excess: (map['excess'] as num).toDouble(),
      description: map['description'] as String,
      assessmentType: AssessmentType.values.byName(map['assessmentType'] as String),
      status: ClaimWorkflowStatus.values.byName(map['status'] as String),
      requestedBy: map['requestedBy'] as String,
      hasPictures: map['hasPictures'] as bool? ?? false,
      hasInvestigatorReport: map['hasInvestigatorReport'] as bool? ?? false,
      sentToDistrictAt: map['sentToDistrictAt'] == null
          ? null
          : _parseDate(map['sentToDistrictAt']),
      customerConfirmedAt: map['customerConfirmedAt'] == null
          ? null
          : _parseDate(map['customerConfirmedAt']),
      assignedPrincipalEngineerId: map['assignedPrincipalEngineerId'] as String?,
      assignedEngineerId: map['assignedEngineerId'] as String?,
      isSevere: map['isSevere'] as bool?,
      severityConfirmed: map['severityConfirmed'] as bool? ?? false,
      preparedConfirmed: map['preparedConfirmed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'claimId': claimId,
      'vehiclePlate': vehiclePlate,
      'insuredName': insuredName,
      'claimNumber': claimNumber,
      'district': district,
      'dateOfAccident': Timestamp.fromDate(dateOfAccident),
      'typeOfAccident': typeOfAccident,
      'location': location,
      'sumInsured': sumInsured,
      'excess': excess,
      'description': description,
      'assessmentType': assessmentType.name,
      'status': status.name,
      'requestedBy': requestedBy,
      'hasPictures': hasPictures,
      'hasInvestigatorReport': hasInvestigatorReport,
      'sentToDistrictAt': sentToDistrictAt == null ? null : Timestamp.fromDate(sentToDistrictAt!),
      'customerConfirmedAt': customerConfirmedAt == null ? null : Timestamp.fromDate(customerConfirmedAt!),
      'assignedPrincipalEngineerId': assignedPrincipalEngineerId,
      'assignedEngineerId': assignedEngineerId,
      'isSevere': isSevere,
      'severityConfirmed': severityConfirmed,
      'preparedConfirmed': preparedConfirmed,
    };
  }

  ClaimModel copyWith({
    String? claimId,
    String? vehiclePlate,
    String? insuredName,
    String? claimNumber,
    String? district,
    DateTime? dateOfAccident,
    String? typeOfAccident,
    String? location,
    double? sumInsured,
    double? excess,
    String? description,
    AssessmentType? assessmentType,
    ClaimWorkflowStatus? status,
    String? requestedBy,
    bool? hasPictures,
    bool? hasInvestigatorReport,
    DateTime? sentToDistrictAt,
    DateTime? customerConfirmedAt,
    String? assignedPrincipalEngineerId,
    String? assignedEngineerId,
    bool? isSevere,
    bool? severityConfirmed,
    bool? preparedConfirmed,
  }) {
    return ClaimModel(
      claimId: claimId ?? this.claimId,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      insuredName: insuredName ?? this.insuredName,
      claimNumber: claimNumber ?? this.claimNumber,
      district: district ?? this.district,
      dateOfAccident: dateOfAccident ?? this.dateOfAccident,
      typeOfAccident: typeOfAccident ?? this.typeOfAccident,
      location: location ?? this.location,
      sumInsured: sumInsured ?? this.sumInsured,
      excess: excess ?? this.excess,
      description: description ?? this.description,
      assessmentType: assessmentType ?? this.assessmentType,
      status: status ?? this.status,
      requestedBy: requestedBy ?? this.requestedBy,
      hasPictures: hasPictures ?? this.hasPictures,
      hasInvestigatorReport: hasInvestigatorReport ?? this.hasInvestigatorReport,
      sentToDistrictAt: sentToDistrictAt ?? this.sentToDistrictAt,
      customerConfirmedAt: customerConfirmedAt ?? this.customerConfirmedAt,
      assignedPrincipalEngineerId: assignedPrincipalEngineerId ?? this.assignedPrincipalEngineerId,
      assignedEngineerId: assignedEngineerId ?? this.assignedEngineerId,
      isSevere: isSevere ?? this.isSevere,
      severityConfirmed: severityConfirmed ?? this.severityConfirmed,
      preparedConfirmed: preparedConfirmed ?? this.preparedConfirmed,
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
