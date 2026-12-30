import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tanggal hari ini tanpa jam. `main.dart` memuatnya ulang saat aplikasi
/// dibuka lagi, sehingga pergantian hari ikut terbaca.
final todayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});
