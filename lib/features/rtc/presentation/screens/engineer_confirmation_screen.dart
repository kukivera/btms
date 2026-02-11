import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/workflow_controller.dart';

class EngineerConfirmationScreen extends StatelessWidget {
  const EngineerConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkflowController>(
      builder: (context, controller, _) {
        final claim = controller.claim;
        final canSkip72h = controller.canSkipToEnglishEstimation();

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
                      Text('Engineer Confirmation',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Text('Claim #: ${claim.claimNumber}'),
                      const SizedBox(height: 8),
                      Text('Assessment Type: ${claim.assessmentType.name}'),
                      const SizedBox(height: 8),
                      Text('Current Status: ${claim.status.name}'),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _safeAction(
                              context,
                              () => controller.engineerConfirmSeverity(
                                severityConfirmed: true,
                              ),
                            ),
                            icon: const Icon(Icons.task_alt),
                            label: const Text('Confirm Triage Severity'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => _safeAction(
                              context,
                              controller.engineerConfirmPreparation,
                            ),
                            icon: const Icon(Icons.handyman),
                            label: const Text('Confirm Preparedness'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: canSkip72h
                                ? () => _safeAction(
                                      context,
                                      controller.skipToEnglishEstimation,
                                    )
                                : null,
                            icon: const Icon(Icons.timer),
                            label: const Text('Skip to English Estimation (72h)'),
                          ),
                        ],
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
