import 'package:flutter/material.dart';

import '../../../gen_l10n/app_localizations.dart';
import '../domain/companion_models.dart';

String spotLabel(AppLocalizations l, MeetSpot s) => switch (s) {
  MeetSpot.gate => l.spotGate,
  MeetSpot.fountain => l.spotFountain,
  MeetSpot.courtyard => l.spotCourtyard,
};

String signalLabel(AppLocalizations l, Signal s) => switch (s) {
  Signal.onMyWay => l.signalOnMyWay,
  Signal.late5 => l.signalLate,
  Signal.here => l.signalHere,
  Signal.cantCome => l.signalCantCome,
  Signal.teaAfter => l.signalTea,
};

IconData signalIcon(Signal s) => switch (s) {
  Signal.onMyWay => Icons.directions_walk,
  Signal.late5 => Icons.schedule,
  Signal.here => Icons.place,
  Signal.cantCome => Icons.close,
  Signal.teaAfter => Icons.local_cafe_outlined,
};

String companionError(AppLocalizations l, String code) => switch (code) {
  'network' => l.errorNetwork,
  'plan_gone' => l.errorPlanGone,
  'plan_full' => l.errorPlanFull,
  'bad_time' => l.errorBadTime,
  'too_many_plans' => l.errorTooManyPlans,
  'suspended' => l.errorSuspended,
  _ => l.errorServer,
};
