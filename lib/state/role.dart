enum AppRole { owner, frontDesk, technician }

extension AppRoleX on AppRole {
  String get label {
    switch (this) {
      case AppRole.owner:
        return 'Owner';
      case AppRole.frontDesk:
        return 'Front Desk';
      case AppRole.technician:
        return 'Technician';
    }
  }
}
