enum PlanStatus {
  ahead,
  on,
  behind,
}

extension PlanStatusExtension on PlanStatus {
  String get label {
    switch (this) {
      case PlanStatus.ahead:
        return 'Ahead Plan';
      case PlanStatus.on:
        return 'On Plan';
      case PlanStatus.behind:
        return 'Behind Plan';
    }
  }
}