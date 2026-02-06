/// One logged drink.
class Item {
  /// Firestore document id, when the record has been saved.
  final String? id;

  /// Time of day shown in the log, for example "8:05 AM".
  final String time;

  /// Asset path of the container icon.
  final String image;
  final double ml;

  /// When the drink was logged. `null` until Firestore assigns the server
  /// timestamp.
  final DateTime? loggedAt;

  const Item({
    this.id,
    required this.time,
    required this.image,
    required this.ml,
    this.loggedAt,
  });

  /// Builds an Item from a Firestore document.
  factory Item.fromMap(Map<String, dynamic> data, {String? id}) {
    final rawTime = data['timestamp'];
    DateTime? loggedAt;
    if (rawTime is DateTime) {
      loggedAt = rawTime;
    } else if (rawTime != null) {
      try {
        // Firestore Timestamp, read without importing cloud_firestore here.
        loggedAt = (rawTime as dynamic).toDate() as DateTime;
      } catch (_) {
        loggedAt = null;
      }
    }
    return Item(
      id: id,
      time: (data['time'] as String?) ?? '',
      image: (data['image'] as String?) ?? '',
      ml: (data['ml'] as num?)?.toDouble() ?? 0.0,
      loggedAt: loggedAt,
    );
  }

  /// Converts the Item to a map for Firestore. The timestamp is added by the
  /// repository as a server timestamp.
  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'image': image,
      'ml': ml,
    };
  }

  Item copyWith({String? id, DateTime? loggedAt}) => Item(
        id: id ?? this.id,
        time: time,
        image: image,
        ml: ml,
        loggedAt: loggedAt ?? this.loggedAt,
      );
}
