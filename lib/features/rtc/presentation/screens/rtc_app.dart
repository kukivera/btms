import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/rtc_repository.dart';
import '../../domain/models/claim_model.dart';
import '../../domain/models/rtc_user_role.dart';
import '../auth/rtc_login_screen.dart';
import '../auth/rtc_session_controller.dart';
import '../controllers/workflow_controller.dart';
import 'rtc_workflow_shell.dart';

class RtcApp extends StatelessWidget {
  const RtcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RtcSessionController()),
        Provider(create: (_) => RtcRepository()),
      ],
      child: const _RtcEntry(),
    );
  }
}

class _RtcEntry extends StatelessWidget {
  const _RtcEntry();

  @override
  Widget build(BuildContext context) {
    return Consumer2<RtcSessionController, RtcRepository>(
      builder: (context, session, repository, _) {
        if (!session.isAuthenticated) {
          return const RtcLoginScreen();
        }

        final seedClaim = ClaimModel(
          claimId: 'temp-claim',
          vehiclePlate: 'temp-plate',
          insuredName: 'N/A',
          claimNumber: 'N/A',
          district: 'N/A',
          dateOfAccident: DateTime.now(),
          typeOfAccident: 'N/A',
          location: 'N/A',
          sumInsured: 0,
          excess: 0,
          description: 'Create a claim from intake page.',
          assessmentType: AssessmentType.damage,
          status: ClaimWorkflowStatus.intakeCreated,
          requestedBy: session.user!.uid,
          hasPictures: false,
          hasInvestigatorReport: false,
        );

        return ChangeNotifierProvider(
          key: ValueKey(session.user!.uid),
          create: (_) => WorkflowController(
            initialClaim: seedClaim,
            currentUserId: session.user!.uid,
            currentRole: session.role ?? RtcUserRole.engineer,
            repository: repository,
          ),
          child: const _RtcAppHome(),
        );
      },
    );
  }
}

class _RtcAppHome extends StatelessWidget {
  const _RtcAppHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const _SessionInfoBar(),
          const Expanded(child: RtcWorkflowShell()),
        ],
      ),
    );
  }
}

class _SessionInfoBar extends StatelessWidget {
  const _SessionInfoBar();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<RtcSessionController>();

    return Material(
      color: Colors.black12,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Text('Signed in as: ${session.user?.email ?? 'unknown'}'),
            const SizedBox(width: 12),
            Text('Role: ${session.role?.label ?? 'unknown'}'),
            const Spacer(),
            TextButton.icon(
              onPressed: () => context.read<RtcSessionController>().signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
