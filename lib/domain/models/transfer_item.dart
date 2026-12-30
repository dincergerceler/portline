enum TransferDirection { outgoing, incoming }

class TransferItem {
  const TransferItem({
    required this.id,
    required this.name,
    required this.path,
    required this.sizeBytes,
    required this.mimeType,
    required this.direction,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String path;
  final int sizeBytes;
  final String mimeType;
  final TransferDirection direction;
  final DateTime createdAt;

  String get extension {
    final idx = name.lastIndexOf('.');
    if (idx == -1 || idx == name.length - 1) return 'FILE';
    return name.substring(idx + 1).toUpperCase();
  }

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (sizeBytes < 1024 * 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sizeBytes': sizeBytes,
      'formattedSize': formattedSize,
      'extension': extension,
      'mimeType': mimeType,
      'direction': direction.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
