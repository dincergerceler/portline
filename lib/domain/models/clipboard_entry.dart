enum ClipboardSource { device, browser }

class ClipboardEntry {
  const ClipboardEntry({
    required this.id,
    required this.text,
    required this.source,
    required this.createdAt,
  });

  final String id;
  final String text;
  final ClipboardSource source;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'source': source.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
