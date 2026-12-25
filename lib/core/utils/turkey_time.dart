/// The wall clock in Türkiye, which has stayed on UTC+3 all year since 2016.
class TurkeyTime {
  static const Duration _offset = Duration(hours: 3);

  /// What a clock in Türkiye shows at [instant].
  ///
  /// The result carries the UTC flag so that two such times can be subtracted
  /// without the visitor's own daylight saving changes getting in the way.
  static DateTime wallClock(DateTime instant) => instant.toUtc().add(_offset);
}
