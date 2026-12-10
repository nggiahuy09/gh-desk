enum PermissionStatus {
  granted,
  // The system pop-up can still ask for it.
  denied,
  // Only system Settings can grant it: a special access, or the user picked "Don't ask again".
  blocked,
  // This device or platform cannot grant it.
  unavailable;

  bool get isGranted => this == PermissionStatus.granted;
}
