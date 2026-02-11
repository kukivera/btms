import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/claim_model.dart';
import '../../domain/models/rtc_user_role.dart';
import '../../domain/models/vehicle_model.dart';
import '../controllers/workflow_controller.dart';

class VehicleClaimIntakeScreen extends StatefulWidget {
  const VehicleClaimIntakeScreen({super.key});

  @override
  State<VehicleClaimIntakeScreen> createState() => _VehicleClaimIntakeScreenState();
}

class _VehicleClaimIntakeScreenState extends State<VehicleClaimIntakeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plateCtrl = TextEditingController(text: 'AA-12345');
  final _chassisCtrl = TextEditingController(text: 'CHS-001');
  final _engineCtrl = TextEditingController(text: 'ENG-001');
  final _makeCtrl = TextEditingController(text: 'Toyota');
  final _modelCtrl = TextEditingController(text: 'Corolla');
  final _yearCtrl = TextEditingController(text: '2022');
  final _bodyTypeCtrl = TextEditingController(text: 'Sedan');
  final _purposeCtrl = TextEditingController(text: 'Private');

  final _claimIdCtrl = TextEditingController(text: 'CLM-001');
  final _claimNoCtrl = TextEditingController(text: 'RTC-2026-0001');
  final _insuredCtrl = TextEditingController(text: 'Sample Insured');
  final _districtCtrl = TextEditingController(text: 'Addis Ketema');
  final _accidentTypeCtrl = TextEditingController(text: 'Collision');
  final _locationCtrl = TextEditingController(text: 'Addis Ababa');
  final _sumInsuredCtrl = TextEditingController(text: '1000000');
  final _excessCtrl = TextEditingController(text: '5000');
  final _descriptionCtrl = TextEditingController(text: 'Bumper damage');
  final _principalEngineerCtrl = TextEditingController(text: 'pe-01');

  PowerSource _powerSource = PowerSource.normal;
  AssessmentType _assessmentType = AssessmentType.damage;
  bool _creating = false;

  @override
  void dispose() {
    _plateCtrl.dispose();
    _chassisCtrl.dispose();
    _engineCtrl.dispose();
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _bodyTypeCtrl.dispose();
    _purposeCtrl.dispose();
    _claimIdCtrl.dispose();
    _claimNoCtrl.dispose();
    _insuredCtrl.dispose();
    _districtCtrl.dispose();
    _accidentTypeCtrl.dispose();
    _locationCtrl.dispose();
    _sumInsuredCtrl.dispose();
    _excessCtrl.dispose();
    _descriptionCtrl.dispose();
    _principalEngineerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkflowController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Vehicle & Claim Intake')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RoleBanner(role: controller.currentRole),
                      const SizedBox(height: 12),
                      Text('Current claim status: ${controller.claim.status.name}'),
                      const SizedBox(height: 16),
                      if (!controller.canCreateVehicleOrClaim)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'You do not have permission to create vehicle or claim records.',
                            ),
                          ),
                        )
                      else ...[
                        _sectionTitle(context, 'Vehicle Data'),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _field(_plateCtrl, 'Plate Number'),
                            _field(_chassisCtrl, 'Chassis No'),
                            _field(_engineCtrl, 'Engine No'),
                            _field(_makeCtrl, 'Make'),
                            _field(_modelCtrl, 'Model'),
                            _field(_yearCtrl, 'Year of Make', keyboardType: TextInputType.number),
                            _field(_bodyTypeCtrl, 'Body Type'),
                            _field(_purposeCtrl, 'Use Purpose'),
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<PowerSource>(
                                value: _powerSource,
                                decoration: const InputDecoration(labelText: 'Power Source'),
                                items: PowerSource.values
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) => setState(() => _powerSource = value!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _sectionTitle(context, 'Claim Data'),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _field(_claimIdCtrl, 'Claim ID'),
                            _field(_claimNoCtrl, 'Claim Number'),
                            _field(_insuredCtrl, 'Insured Name'),
                            _field(_districtCtrl, 'District'),
                            _field(_accidentTypeCtrl, 'Type of Accident'),
                            _field(_locationCtrl, 'Location'),
                            _field(_sumInsuredCtrl, 'Sum Insured', keyboardType: TextInputType.number),
                            _field(_excessCtrl, 'Excess', keyboardType: TextInputType.number),
                            _field(_descriptionCtrl, 'Description', width: 452),
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<AssessmentType>(
                                value: _assessmentType,
                                decoration: const InputDecoration(labelText: 'Assessment Type'),
                                items: AssessmentType.values
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) => setState(() => _assessmentType = value!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _sectionTitle(context, 'Assignment'),
                        _field(_principalEngineerCtrl, 'Principal Engineer User ID'),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _creating
                              ? null
                              : () => _safeCreateAndAssign(context, controller),
                          icon: _creating
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.save),
                          label: const Text('Create Vehicle + Claim & Assign Principal Engineer'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    double width = 220,
  }) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Required';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _safeCreateAndAssign(BuildContext context, WorkflowController controller) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _creating = true);
    try {
      final now = DateTime.now();
      final vehicle = VehicleModel(
        plateNumber: _plateCtrl.text.trim(),
        chassisNo: _chassisCtrl.text.trim(),
        engineNo: _engineCtrl.text.trim(),
        make: _makeCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        yearOfMake: int.parse(_yearCtrl.text.trim()),
        bodyType: _bodyTypeCtrl.text.trim(),
        powerSource: _powerSource,
        usePurpose: _purposeCtrl.text.trim(),
        createdAt: now,
        createdBy: controller.currentUserId,
      );

      final claim = ClaimModel(
        claimId: _claimIdCtrl.text.trim(),
        vehiclePlate: _plateCtrl.text.trim(),
        insuredName: _insuredCtrl.text.trim(),
        claimNumber: _claimNoCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        dateOfAccident: now,
        typeOfAccident: _accidentTypeCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        sumInsured: double.parse(_sumInsuredCtrl.text.trim()),
        excess: double.parse(_excessCtrl.text.trim()),
        description: _descriptionCtrl.text.trim(),
        assessmentType: _assessmentType,
        status: ClaimWorkflowStatus.intakeCreated,
        requestedBy: controller.currentUserId,
        hasPictures: false,
        hasInvestigatorReport: false,
      );

      await controller.createVehicleAndClaim(vehicle: vehicle, claim: claim);
      await controller.assignToPrincipalEngineer(
        principalEngineerUserId: _principalEngineerCtrl.text.trim(),
      );

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle and claim created successfully.')),
      );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }
}

class _RoleBanner extends StatelessWidget {
  const _RoleBanner({required this.role});

  final RtcUserRole role;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Logged in as: ${role.label}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
