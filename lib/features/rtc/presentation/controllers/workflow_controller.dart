import 'package:flutter/material.dart';

import '../../data/repositories/rtc_repository.dart';
import '../../domain/models/claim_model.dart';
import '../../domain/models/rtc_user_role.dart';
import '../../domain/models/vehicle_model.dart';

class WorkflowController extends ChangeNotifier {
  WorkflowController({
    required ClaimModel initialClaim,
    required this.currentUserId,
    required RtcUserRole currentRole,
    required RtcRepository repository,
  })  : _claim = initialClaim,
        _currentRole = currentRole,
        _repository = repository;

  final RtcRepository _repository;
  ClaimModel _claim;
  String currentUserId;
  RtcUserRole _currentRole;
  String? _assignedPrincipalEngineerId;

  ClaimModel get claim => _claim;
  RtcUserRole get currentRole => _currentRole;
  String? get assignedPrincipalEngineerId => _assignedPrincipalEngineerId;

  set currentRole(RtcUserRole role) {
    _currentRole = role;
    notifyListeners();
  }

  bool get canCreateVehicleOrClaim {
    if (_currentRole == RtcUserRole.teamLeader) {
      return true;
    }

    if (_currentRole == RtcUserRole.principalEngineer) {
      return _assignedPrincipalEngineerId == currentUserId;
    }

    return false;
  }

  Future<void> createVehicleAndClaim({
    required VehicleModel vehicle,
    required ClaimModel claim,
  }) async {
    if (!canCreateVehicleOrClaim) {
      throw StateError('Only Team Leader or assigned Principal Engineer can create records.');
    }

    await _repository.createOrUpdateVehicle(vehicle);
    await _repository.createClaim(claim);
    _claim = claim;
    notifyListeners();
  }

  Future<void> refreshClaim() async {
    final latest = await _repository.getClaim(
      vehiclePlate: _claim.vehiclePlate,
      claimId: _claim.claimId,
    );

    if (latest != null) {
      _claim = latest;
      _assignedPrincipalEngineerId = latest.assignedPrincipalEngineerId;
      notifyListeners();
    }
  }

  Future<void> assignToPrincipalEngineer({required String principalEngineerUserId}) async {
    _requireAnyRole({RtcUserRole.teamLeader});
    _ensureStatus(ClaimWorkflowStatus.intakeCreated);

    _assignedPrincipalEngineerId = principalEngineerUserId;
    _claim = _claim.copyWith(
      assignedPrincipalEngineerId: principalEngineerUserId,
      status: ClaimWorkflowStatus.assignedToPrincipalEngineer,
    );
    await _persist();
  }

  Future<void> assignToEngineer({
    required AssessmentType assessmentType,
    required String engineerUserId,
  }) async {
    _requirePrincipalEngineerAssignment();
    _ensureStatus(ClaimWorkflowStatus.assignedToPrincipalEngineer);

    _claim = _claim.copyWith(
      assessmentType: assessmentType,
      assignedEngineerId: engineerUserId,
      status: ClaimWorkflowStatus.assignedToEngineer,
    );
    await _persist();
  }

  Future<void> markTriageSeverity({required bool isSevere}) async {
    _requireAnyRole({RtcUserRole.mechanicTeamLeader});
    _ensureStatus(ClaimWorkflowStatus.assignedToEngineer);

    _claim = _claim.copyWith(
      isSevere: isSevere,
      status: isSevere
          ? ClaimWorkflowStatus.severeSurveyCompleted
          : ClaimWorkflowStatus.normalTowCompleted,
    );
    await _persist();
  }

  Future<void> engineerConfirmSeverity({required bool severityConfirmed}) async {
    _requireAnyRole({RtcUserRole.engineer});

    if (!severityConfirmed) {
      throw StateError('Engineer must confirm severity before proceeding.');
    }

    final allowedPrevious = {
      ClaimWorkflowStatus.severeSurveyCompleted,
      ClaimWorkflowStatus.normalTowCompleted,
    };

    if (!allowedPrevious.contains(_claim.status)) {
      throw StateError('Current state does not allow severity confirmation.');
    }

    _claim = _claim.copyWith(
      severityConfirmed: true,
      status: ClaimWorkflowStatus.triageSeverityConfirmed,
    );
    await _persist();
  }

  Future<void> markPreparedByMechanic() async {
    _requireAnyRole({RtcUserRole.mechanicTeamLeader});
    _ensureStatus(ClaimWorkflowStatus.triageSeverityConfirmed);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.preparedByMechanic);
    await _persist();
  }

  Future<void> engineerConfirmPreparation() async {
    _requireAnyRole({RtcUserRole.engineer});
    _ensureStatus(ClaimWorkflowStatus.preparedByMechanic);
    _claim = _claim.copyWith(
      preparedConfirmed: true,
      status: ClaimWorkflowStatus.preparationConfirmedByEngineer,
    );
    await _persist();
  }

  Future<void> draftAmharicReport() async {
    _requireAnyRole({RtcUserRole.engineer});
    _ensureStatus(ClaimWorkflowStatus.preparationConfirmedByEngineer);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.amharicReportDrafted);
    await _persist();
  }

  Future<void> principalEngineerApproveReport() async {
    _requirePrincipalEngineerAssignment();
    _ensureStatus(ClaimWorkflowStatus.amharicReportDrafted);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.principalEngineerApproved);
    await _persist();
  }

  Future<void> sendToDistrict() async {
    _requirePrincipalEngineerAssignment();
    _ensureStatus(ClaimWorkflowStatus.principalEngineerApproved);

    _claim = _claim.copyWith(
      status: ClaimWorkflowStatus.sentToDistrict,
      sentToDistrictAt: DateTime.now(),
    );
    await _persist();
  }

  bool canSkipToEnglishEstimation({DateTime? now}) {
    if (_claim.status != ClaimWorkflowStatus.sentToDistrict ||
        _claim.sentToDistrictAt == null ||
        _claim.customerConfirmedAt != null) {
      return false;
    }

    final elapsed = (now ?? DateTime.now()).difference(_claim.sentToDistrictAt!);
    return elapsed.inHours >= 72;
  }

  Future<void> skipToEnglishEstimation({DateTime? now}) async {
    _requireAnyRole({RtcUserRole.engineer});
    if (!canSkipToEnglishEstimation(now: now)) {
      throw StateError('Claim is not eligible for 72-hour skip.');
    }

    _claim = _claim.copyWith(status: ClaimWorkflowStatus.englishEstimation);
    await _persist();
  }

  Future<void> districtRequestDealerAssessment() async {
    _requireAnyRole({RtcUserRole.districtOfficer});
    _ensureAssessmentType(AssessmentType.dealer);
    _ensureStatus(ClaimWorkflowStatus.assignedToEngineer);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.dealerRequestedByDistrict);
    await _persist();
  }

  Future<void> engineerConfirmDealerAssessmentDone() async {
    _requireAnyRole({RtcUserRole.engineer});
    _ensureAssessmentType(AssessmentType.dealer);
    _ensureStatus(ClaimWorkflowStatus.dealerRequestedByDistrict);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.dealerAssessmentConfirmed);
    await _persist();
  }

  Future<void> submitDealerInvoice() async {
    _requireAnyRole({RtcUserRole.engineer});
    _ensureAssessmentType(AssessmentType.dealer);
    _ensureStatus(ClaimWorkflowStatus.dealerAssessmentConfirmed);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.dealerInvoiceSubmitted);
    await _persist();
  }

  Future<void> requestDealerInvoiceAdjustment() async {
    _requireAnyRole({RtcUserRole.districtOfficer});
    _ensureAssessmentType(AssessmentType.dealer);
    _ensureStatus(ClaimWorkflowStatus.dealerInvoiceSubmitted);
    _claim = _claim.copyWith(status: ClaimWorkflowStatus.dealerAdjustmentRequested);
    await _persist();
  }

  Future<void> approveDealerInvoice() async {
    _requireAnyRole({RtcUserRole.principalEngineer, RtcUserRole.teamLeader});
    _ensureAssessmentType(AssessmentType.dealer);

    final allowedStates = {
      ClaimWorkflowStatus.dealerInvoiceSubmitted,
      ClaimWorkflowStatus.dealerAdjustmentRequested,
    };

    if (!allowedStates.contains(_claim.status)) {
      throw StateError('Dealer invoice can only be approved from invoice states.');
    }

    _claim = _claim.copyWith(status: ClaimWorkflowStatus.dealerInvoiceApproved);
    await _persist();
  }

  Future<void> _persist() async {
    await _repository.updateClaim(_claim);
    notifyListeners();
  }

  void _ensureStatus(ClaimWorkflowStatus expected) {
    if (_claim.status != expected) {
      throw StateError(
        'Invalid state transition: expected ${expected.name}, got ${_claim.status.name}',
      );
    }
  }

  void _ensureAssessmentType(AssessmentType expected) {
    if (_claim.assessmentType != expected) {
      throw StateError(
        'Invalid assessment type for this action: expected ${expected.name}, got ${_claim.assessmentType.name}',
      );
    }
  }

  void _requireAnyRole(Set<RtcUserRole> roles) {
    if (!roles.contains(_currentRole)) {
      throw StateError('Role ${_currentRole.label} is not allowed to perform this action.');
    }
  }

  void _requirePrincipalEngineerAssignment() {
    _requireAnyRole({RtcUserRole.principalEngineer});

    if (_assignedPrincipalEngineerId != currentUserId) {
      throw StateError('Only assigned Principal Engineer can perform this action.');
    }
  }
}
