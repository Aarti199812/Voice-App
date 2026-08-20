double normalizeDb(
  double db, {
  double minDb = -50,
  double maxDb = 0,
}) {
  if (db.isNaN || db.isInfinite) return 0;
  final clamped = db.clamp(minDb, maxDb);
  return ((clamped - minDb) / (maxDb - minDb)).clamp(0.0, 1.0);
}

List<double> downsampleWaveform(List<double> samples, int targetLength) {
  if (targetLength <= 0) return const [];
  if (samples.isEmpty) return const [];
  if (samples.length <= targetLength) {
    return List<double>.from(samples);
  }

  final out = <double>[];
  final bucketSize = samples.length / targetLength;
  for (var i = 0; i < targetLength; i++) {
    final start = (i * bucketSize).floor();
    var end = ((i + 1) * bucketSize).ceil();
    if (end > samples.length) end = samples.length;
    if (end <= start) {
      out.add(samples[start.clamp(0, samples.length - 1)]);
      continue;
    }
    var peak = 0.0;
    for (var j = start; j < end; j++) {
      final value = samples[j].abs();
      if (value > peak) peak = value;
    }
    out.add(peak.clamp(0.0, 1.0));
  }
  return out;
}

List<double> appendLiveSample(List<double> live, double sample, {int maxBars = 72}) {
  final next = List<double>.from(live)..add(sample.clamp(0.0, 1.0));
  if (next.length <= maxBars) return next;
  return next.sublist(next.length - maxBars);
}
