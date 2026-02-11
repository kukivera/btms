enum RtcUserRole {
  admin,
  teamLeader,
  principalEngineer,
  engineer,
  mechanicTeamLeader,
  surveyor,
  driver,
  districtOfficer,
}

extension RtcUserRoleX on RtcUserRole {
  String get label {
    switch (this) {
      case RtcUserRole.admin:
        return 'Admin';
      case RtcUserRole.teamLeader:
        return 'Team Leader';
      case RtcUserRole.principalEngineer:
        return 'Principal Engineer';
      case RtcUserRole.engineer:
        return 'Engineer';
      case RtcUserRole.mechanicTeamLeader:
        return 'Mechanic Team Leader';
      case RtcUserRole.surveyor:
        return 'Surveyor';
      case RtcUserRole.driver:
        return 'Driver';
      case RtcUserRole.districtOfficer:
        return 'District Officer';
    }
  }
}
