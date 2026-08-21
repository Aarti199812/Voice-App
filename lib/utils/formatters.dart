import 'package:intl/intl.dart';

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

/// Live capture clock: always `HH:MM:SS`, starts at `00:00:00`.
String formatClock(Duration duration) {
  final hours = duration.inHours.toString().padLeft(2, '0');
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

/// iOS Voice Memos style: `0:04`, `12:05`.
String formatCompact(Duration duration) {
  final abs = duration.abs();
  final seconds = abs.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (abs.inHours > 0) {
    final minutes = abs.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '${abs.inHours}:$minutes:$seconds';
  }
  return '${abs.inMinutes}:$seconds';
}

String formatRemaining(Duration position, Duration duration) {
  final left = duration - position;
  if (left <= Duration.zero) return '-0:00';
  return '-${formatCompact(left)}';
}

String defaultRecordingTitle(DateTime dateTime) {
  return DateFormat('d MMM, h:mm a').format(dateTime);
}

String formatNoteDate(DateTime dateTime, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final local = dateTime.toLocal();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  final diff = today.difference(day).inDays;

  final time = DateFormat('h:mm a').format(local);
  if (diff == 0) return 'Today · $time';
  if (diff == 1) return 'Yesterday · $time';
  if (current.year == local.year) {
    return '${DateFormat('d MMM').format(local)} · $time';
  }
  return '${DateFormat('d MMM y').format(local)} · $time';
}

String groupLabelFor(DateTime dateTime, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final local = dateTime.toLocal();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  final diff = today.difference(day).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return 'This week';
  if (current.year == local.year) return DateFormat('MMMM').format(local);
  return DateFormat('MMMM y').format(local);
}
