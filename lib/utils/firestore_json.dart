/// Reads a date from local primitive data (DateTime or ISO string).
DateTime readDate(dynamic value) {
  return switch (value) {
    DateTime date => date,
    String text => DateTime.tryParse(text) ?? DateTime.now(),
    _ => DateTime.now(),
  };
}

/// Writes a date as an ISO 8601 string — safe for Hive and general JSON.
/// Use this in model toJson()/toMap() methods.
String writeDate(DateTime value) => value.toIso8601String();

/// Recursively sanitizes a map/list so it is safe for Hive storage.
/// Converts DateTime → ISO string and cleans nested maps/lists.
dynamic sanitizeForHive(dynamic value) {
  return switch (value) {
    DateTime dt => dt.toIso8601String(),
    Map<dynamic, dynamic> m =>
      m.map((key, val) => MapEntry(key, sanitizeForHive(val))),
    List<dynamic> l => l.map(sanitizeForHive).toList(),
    _ => value,
  };
}
