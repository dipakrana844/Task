import 'package:flutter/material.dart';
import 'package:task/features/checkin/domain/entities/checkin_enums.dart';
import '../i18n/app_localizations.dart';

extension AdherenceLocalization on Adherence {
  String getLocalizedLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (this) {
      case Adherence.completed:
        return l10n.checkin_adherence_completed;
      case Adherence.partial:
        return l10n.checkin_adherence_partial;
      case Adherence.missed:
        return l10n.checkin_adherence_missed;
    }
  }
}

extension WellbeingLocalization on Wellbeing {
  String getLocalizedLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (this) {
      case Wellbeing.good:
        return l10n.checkin_wellbeing_good;
      case Wellbeing.okay:
        return l10n.checkin_wellbeing_okay;
      case Wellbeing.needsSupport:
        return l10n.checkin_wellbeing_needs_support;
    }
  }
}
