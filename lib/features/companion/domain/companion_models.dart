/// Who a plan is open to. Plans are only ever shown inside the same circle.
enum Circle { men, women }

/// Meeting spots are fixed, public and at the mosque by design.
enum MeetSpot { gate, fountain, courtyard }

/// Preset messages instead of free text: enough to coordinate, nothing to
/// moderate and no way to ask a stranger for personal details.
enum Signal { onMyWay, late5, here, cantCome, teaAfter }

class CompanionProfile {
  final String name;
  final Circle circle;
  const CompanionProfile({required this.name, required this.circle});
}

class CompanionMember {
  final String id;
  final String name;
  final Signal? signal;
  const CompanionMember({required this.id, required this.name, this.signal});
}

class CompanionPlan {
  final String id;
  final String mosqueName;
  final double lat;
  final double lon;
  final String prayer;
  final DateTime meetAt;
  final MeetSpot spot;

  /// Host first.
  final List<CompanionMember> members;
  final bool mine;
  final bool joined;

  const CompanionPlan({
    required this.id,
    required this.mosqueName,
    required this.lat,
    required this.lon,
    required this.prayer,
    required this.meetAt,
    required this.spot,
    required this.members,
    required this.mine,
    required this.joined,
  });

  factory CompanionPlan.fromJson(Map<String, dynamic> j) => CompanionPlan(
    id: j['id'] as String,
    mosqueName: j['mosque_name'] as String,
    lat: (j['lat'] as num).toDouble(),
    lon: (j['lon'] as num).toDouble(),
    prayer: j['prayer'] as String,
    meetAt: DateTime.parse(j['meet_at'] as String).toLocal(),
    spot: MeetSpot.values.byName(j['spot'] as String),
    mine: j['mine'] as bool,
    joined: j['joined'] as bool,
    members: [
      for (final m in (j['members'] as List? ?? const []))
        CompanionMember(
          id: m['id'] as String,
          name: m['name'] as String,
          signal: Signal.values.asNameMap()[m['signal']],
        ),
    ],
  );
}
