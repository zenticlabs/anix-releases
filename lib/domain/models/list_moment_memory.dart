/// What the messages over the list have already said on this device. Days are
/// counted from the epoch ([dayOf]).
class ListMomentMemory {
  const ListMomentMemory({
    this.month,
    this.anniversary,
    this.lastTitle,
    this.stopped = const {},
    this.ignored = 0,
    this.nearlyDone = const {},
  });

  factory ListMomentMemory.fromPairs(Iterable<String> pairs) {
    int? month, anniversary, lastTitle;
    var ignored = 0;
    final stopped = <int, int>{};
    final nearlyDone = <int, ({int left, int day})>{};
    for (final pair in pairs) {
      final [key, ...rest] = pair.split(':');
      final values = [for (final part in rest) ?int.tryParse(part)];
      switch ((key, values)) {
        case ('month', [final value]):
          month = value;
        case ('anniversary', [final value]):
          anniversary = value;
        case ('lastTitle', [final value]):
          lastTitle = value;
        case ('ignored', [final value]):
          ignored = value;
        case ('stopped', [final id, final day]):
          stopped[id] = day;
        case ('nearlyDone', [final id, final left, final day]):
          nearlyDone[id] = (left: left, day: day);
        default:
      }
    }
    return ListMomentMemory(
      month: month,
      anniversary: anniversary,
      lastTitle: lastTitle,
      stopped: stopped,
      ignored: ignored,
      nearlyDone: nearlyDone,
    );
  }

  /// The month last told about, as [monthOf].
  final int? month;

  /// The day of the last anniversary, and of the last "almost out".
  final int? anniversary;
  final int? lastTitle;

  /// The day each stopped title was last brought up.
  final Map<int, int> stopped;

  /// How many of those in a row led to nothing.
  final int ignored;

  /// How much was left of each title nearly done when it was last brought up,
  /// and the day.
  final Map<int, ({int left, int day})> nearlyDone;

  static int dayOf(DateTime moment) =>
      DateTime.utc(
        moment.year,
        moment.month,
        moment.day,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  static int monthOf(DateTime moment) => moment.year * 12 + moment.month - 1;

  List<String> toPairs() => [
    if (month case final value?) 'month:$value',
    if (anniversary case final value?) 'anniversary:$value',
    if (lastTitle case final value?) 'lastTitle:$value',
    if (ignored > 0) 'ignored:$ignored',
    for (final MapEntry(:key, :value) in stopped.entries) 'stopped:$key:$value',
    for (final MapEntry(:key, :value) in nearlyDone.entries)
      'nearlyDone:$key:${value.left}:${value.day}',
  ];

  ListMomentMemory copyWith({
    int? month,
    int? anniversary,
    int? lastTitle,
    Map<int, int>? stopped,
    int? ignored,
    Map<int, ({int left, int day})>? nearlyDone,
  }) => ListMomentMemory(
    month: month ?? this.month,
    anniversary: anniversary ?? this.anniversary,
    lastTitle: lastTitle ?? this.lastTitle,
    stopped: stopped ?? this.stopped,
    ignored: ignored ?? this.ignored,
    nearlyDone: nearlyDone ?? this.nearlyDone,
  );
}
