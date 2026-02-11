import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/rtc_user_role.dart';
import '../controllers/workflow_controller.dart';
import 'engineer_confirmation_screen.dart';
import 'mechanic_triage_screen.dart';
import 'vehicle_claim_intake_screen.dart';

class RtcWorkflowShell extends StatefulWidget {
  const RtcWorkflowShell({super.key});

  @override
  State<RtcWorkflowShell> createState() => _RtcWorkflowShellState();
}

class _RtcWorkflowShellState extends State<RtcWorkflowShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkflowController>();
    final destinations = _destinationsForRole(controller.currentRole);
    final currentIndex = _selectedIndex.clamp(0, destinations.length - 1);

    if (currentIndex != _selectedIndex) {
      _selectedIndex = currentIndex;
    }

    final page = destinations[currentIndex].page;

    return Theme(
      data: _buildTheme(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          if (isDesktop) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    extended: constraints.maxWidth > 1200,
                    selectedIndex: currentIndex,
                    onDestinationSelected: (value) => setState(() => _selectedIndex = value),
                    destinations: destinations
                        .map(
                          (item) => NavigationRailDestination(
                            icon: Icon(item.icon),
                            label: Text(item.label),
                          ),
                        )
                        .toList(),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: page),
                ],
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(title: const Text('RTC Claim Follow-up')),
            drawer: Drawer(
              child: ListView(
                children: [
                  const DrawerHeader(child: Text('RTC Navigation')),
                  for (int i = 0; i < destinations.length; i++)
                    ListTile(
                      leading: Icon(destinations[i].icon),
                      title: Text(destinations[i].label),
                      selected: i == currentIndex,
                      onTap: () {
                        setState(() => _selectedIndex = i);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
            body: page,
          );
        },
      ),
    );
  }

  List<_NavItem> _destinationsForRole(RtcUserRole role) {
    switch (role) {
      case RtcUserRole.teamLeader:
      case RtcUserRole.principalEngineer:
        return const [
          _NavItem('Intake', Icons.playlist_add_check, VehicleClaimIntakeScreen()),
          _NavItem('Engineer', Icons.engineering, EngineerConfirmationScreen()),
        ];
      case RtcUserRole.mechanicTeamLeader:
        return const [
          _NavItem('Triage', Icons.car_repair, MechanicTriageScreen()),
        ];
      case RtcUserRole.engineer:
        return const [
          _NavItem('Engineer', Icons.engineering, EngineerConfirmationScreen()),
          _NavItem('Triage', Icons.car_repair, MechanicTriageScreen()),
        ];
      default:
        return const [
          _NavItem('Intake', Icons.playlist_add_check, VehicleClaimIntakeScreen()),
        ];
    }
  }

  ThemeData _buildTheme(BuildContext context) {
    final base = Theme.of(context);
    final colors = ColorScheme.fromSeed(seedColor: Colors.indigo);

    return base.copyWith(
      colorScheme: colors,
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      cardTheme: CardTheme(
        elevation: 0.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: base.textTheme.apply(bodyColor: const Color(0xFF122036)),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.page);

  final String label;
  final IconData icon;
  final Widget page;
}
