import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/adhkar.dart';
import '../data/books.dart';

/// عنوان لوحة تحكم غرباء (Laravel + Filament) بعد تثبيتها على استضافتك.
/// مثال: 'https://admin.ghurba.app' — اتركه فارغاً لتعطيل المحتوى البعيد.
const String kAdminBaseUrl = '';

const Map<String, IconData> _iconMap = {
  'sun': Icons.wb_sunny_outlined,
  'cloud': Icons.cloud_outlined,
  'heart': Icons.favorite_outline,
  'moon': Icons.nightlight_outlined,
  'plant': Icons.spa_outlined,
  'compass': Icons.explore_outlined,
  'star': Icons.auto_awesome,
};

/// أذكار إضافية من لوحة التحكم — تُدمج مع الأذكار المضمّنة.
final remoteAdhkarProvider =
    FutureProvider<List<ZikrCategory>>((ref) async {
  if (kAdminBaseUrl.isEmpty) return const [];
  try {
    final res = await http
        .get(Uri.parse('$kAdminBaseUrl/api/v1/adhkar'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return const [];
    final body =
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final categories = (body['categories'] as List?) ?? [];
    return [
      for (final c in categories)
        ZikrCategory(
          id: 'remote_${c['id']}',
          title: c['title'] as String? ?? '',
          icon: _iconMap[c['icon'] as String? ?? ''] ?? Icons.auto_awesome,
          items: [
            for (final z in (c['adhkar'] as List?) ?? [])
              Zikr(
                id: 'remote_z${z['id']}',
                text: z['text'] as String? ?? '',
                count: (z['count'] as num?)?.toInt() ?? 1,
                source: z['source'] as String? ?? '',
                note: z['note'] as String?,
              ),
          ],
        ),
    ];
  } catch (_) {
    return const [];
  }
});

/// صوتيات مختارة من لوحة التحكم.
class RemoteAudioItem {
  final String title;
  final String reciter;
  final String url;

  const RemoteAudioItem({
    required this.title,
    required this.reciter,
    required this.url,
  });
}

final remoteAudioProvider =
    FutureProvider<List<RemoteAudioItem>>((ref) async {
  if (kAdminBaseUrl.isEmpty) return const [];
  try {
    final res = await http
        .get(Uri.parse('$kAdminBaseUrl/api/v1/audio'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return const [];
    final body =
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final items = (body['audio'] as List?) ?? [];
    return [
      for (final a in items)
        if ((a['url'] as String?)?.isNotEmpty ?? false)
          RemoteAudioItem(
            title: a['title'] as String? ?? '',
            reciter: a['reciter'] as String? ?? '',
            url: a['url'] as String,
          ),
    ];
  } catch (_) {
    return const [];
  }
});

/// كتب PDF من لوحة التحكم.
final remoteBooksProvider = FutureProvider<List<Book>>((ref) async {
  if (kAdminBaseUrl.isEmpty) return const [];
  try {
    final res = await http
        .get(Uri.parse('$kAdminBaseUrl/api/v1/books'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return const [];
    final body =
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final items = (body['books'] as List?) ?? [];
    return [
      for (final b in items)
        if ((b['url'] as String?)?.isNotEmpty ?? false)
          Book(
            id: 'remote_${b['id']}',
            title: b['title'] as String? ?? '',
            author: b['author'] as String? ?? '',
            category: b['category'] as String? ?? 'كتب',
            url: b['url'] as String,
            sizeMb: (b['size_mb'] as num?)?.toDouble() ?? 0,
          ),
    ];
  } catch (_) {
    return const [];
  }
});
