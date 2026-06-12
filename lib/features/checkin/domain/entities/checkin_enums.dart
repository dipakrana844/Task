enum Adherence {
  completed,
  partial,
  missed;

  String toMapValue() {
    switch (this) {
      case Adherence.completed:
        return 'completed';
      case Adherence.partial:
        return 'partial';
      case Adherence.missed:
        return 'missed';
    }
  }

  static Adherence fromMapValue(String val) {
    switch (val) {
      case 'completed':
        return Adherence.completed;
      case 'partial':
        return Adherence.partial;
      case 'missed':
      default:
        return Adherence.missed;
    }
  }
}

enum Wellbeing {
  good,
  okay,
  needsSupport;

  String toMapValue() {
    switch (this) {
      case Wellbeing.good:
        return 'good';
      case Wellbeing.okay:
        return 'okay';
      case Wellbeing.needsSupport:
        return 'needs_support';
    }
  }

  static Wellbeing fromMapValue(String val) {
    switch (val) {
      case 'good':
        return Wellbeing.good;
      case 'okay':
        return Wellbeing.okay;
      case 'needs_support':
      case 'needs support':
      default:
        return Wellbeing.needsSupport;
    }
  }
}
