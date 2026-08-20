class VoiceNote {
  VoiceNote({
    required this.id,
    required this.title,
    required this.fileName,
    required this.createdAt,
    required this.duration,
    required this.waveform,
    this.isFavorite = false,
  });

  final String id;
  String title;
  final String fileName;
  final DateTime createdAt;
  Duration duration;
  List<double> waveform;
  bool isFavorite;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fileName': fileName,
        'createdAt': createdAt.toIso8601String(),
        'durationMs': duration.inMilliseconds,
        'waveform': waveform,
        'isFavorite': isFavorite,
      };

  factory VoiceNote.fromJson(Map<String, dynamic> json) {
    return VoiceNote(
      id: json['id'] as String,
      title: json['title'] as String,
      fileName: json['fileName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 0),
      waveform: (json['waveform'] as List<dynamic>? ?? const [])
          .map((item) => (item as num).toDouble())
          .toList(),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  VoiceNote copyWith({
    String? title,
    Duration? duration,
    List<double>? waveform,
    bool? isFavorite,
  }) {
    return VoiceNote(
      id: id,
      title: title ?? this.title,
      fileName: fileName,
      createdAt: createdAt,
      duration: duration ?? this.duration,
      waveform: waveform ?? this.waveform,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class RecordingResult {
  const RecordingResult({
    required this.id,
    required this.fileName,
    required this.duration,
    required this.waveform,
    required this.createdAt,
  });

  final String id;
  final String fileName;
  final Duration duration;
  final List<double> waveform;
  final DateTime createdAt;
}

enum RecordQuality { standard, high, studio }

extension RecordQualityX on RecordQuality {
  String get label => switch (this) {
        RecordQuality.standard => 'Standard',
        RecordQuality.high => 'High',
        RecordQuality.studio => 'Studio',
      };

  String get subtitle => switch (this) {
        RecordQuality.standard => '64 kbps · smaller files',
        RecordQuality.high => '128 kbps · daily notes',
        RecordQuality.studio => '256 kbps · extra detail',
      };

  int get bitRate => switch (this) {
        RecordQuality.standard => 64000,
        RecordQuality.high => 128000,
        RecordQuality.studio => 256000,
      };

  int get sampleRate => switch (this) {
        RecordQuality.standard => 22050,
        RecordQuality.high => 44100,
        RecordQuality.studio => 48000,
      };

  static RecordQuality fromName(String? name) {
    return RecordQuality.values.firstWhere(
      (value) => value.name == name,
      orElse: () => RecordQuality.high,
    );
  }
}
