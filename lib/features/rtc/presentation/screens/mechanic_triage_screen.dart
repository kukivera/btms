import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/workflow_controller.dart';

class MechanicTriageScreen extends StatelessWidget {
  const MechanicTriageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkflowController>(
      builder: (context, controller, _) {
        final claim = controller.claim;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mechanic Team Leader - Triage',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Text('Claim #: ${claim.claimNumber}'),
                      const SizedBox(height: 8),
                      Text('Vehicle Plate: ${claim.vehiclePlate}'),
                      const SizedBox(height: 8),
                      Text('Current Status: ${claim.status.name}'),
                      const SizedBox(height: 24),
                      const Text('Select severity:'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _safeAction(
                              context,
                              () => controller.markTriageSeverity(isSevere: true),
                            ),
                            icon: const Icon(Icons.warning_amber),
                            label: const Text('Severe'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => _safeAction(
                              context,
                              () => controller.markTriageSeverity(isSevere: false),
                            ),
                            icon: const Icon(Icons.build),
                            label: const Text('Normal'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => _safeAction(
                          context,
                          controller.markPreparedByMechanic,
                        ),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Mark vehicle as Prepared'),
                      ),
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

  Future<void> _safeAction(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action completed successfully.')),
      );
    } on StateError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? error.toString())),
      );
    }
  }
}
