import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/surahs.dart';
import '../services/prayer.dart';
import '../l10n.dart';
import '../theme.dart';

/// شاشة اتجاه القبلة — بوصلة تدور نحو الكعبة.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final prayer = ref.watch(prayerInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('اتجاه القبلة', 'Qibla Direction'))),
      body: prayer.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: c.gold)),
        error: (e, _) => Center(
            child: Text('تعذر تحديد الموقع',
                style: TextStyle(color: c.text))),
        data: (info) {
          final qibla = Qibla(info.coords).direction;
          return StreamBuilder<CompassEvent>(
            stream: FlutterCompass.events,
            builder: (context, snap) {
              final heading = snap.data?.heading;
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (heading == null) ...[
                      Icon(Icons.explore_outlined,
                          size: 72, color: c.gold),
                      const SizedBox(height: 16),
                      Text(
                        'اتجاه القبلة: ${arabicDigits(qibla.round())}° من الشمال',
                        style: TextStyle(fontSize: 18, color: c.text),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'البوصلة غير متوفرة على هذا الجهاز — استخدم بوصلة خارجية ووجّهها للزاوية أعلاه',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(fontSize: 13, color: c.textDim),
                        ),
                      ),
                    ] else
                      _CompassDial(qibla: qibla, heading: heading),
                    const SizedBox(height: 24),
                    if (info.usedFallback)
                      Text('محسوبة من موقع مكة الافتراضي — فعّل الموقع لدقة أعلى',
                          style: TextStyle(fontSize: 12, color: c.textDim)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CompassDial extends StatelessWidget {
  final double qibla;
  final double heading;

  const _CompassDial({required this.qibla, required this.heading});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    // زاوية دوران السهم نحو القبلة نسبةً لاتجاه الجهاز.
    final delta = (qibla - heading) * math.pi / 180;
    final degreesOff = ((qibla - heading) % 360 + 360) % 360;
    final aligned = degreesOff < 4 || degreesOff > 356;

    return Column(
      children: [
        Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [c.card, c.surface],
            ),
            border: Border.all(
                color: aligned ? c.green : c.cardBorder, width: 3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // علامة الشمال تدور مع الجهاز
              Transform.rotate(
                angle: -heading * math.pi / 180,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text('ش',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: c.textDim)),
                  ),
                ),
              ),
              // سهم القبلة
              Transform.rotate(
                angle: delta,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🕋', style: TextStyle(fontSize: 36)),
                    Icon(Icons.navigation,
                        size: 90, color: aligned ? c.green : c.gold),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          aligned
              ? 'أنت الآن باتجاه القبلة ✓'
              : 'اتجاه القبلة: ${arabicDigits(qibla.round())}° من الشمال',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: aligned ? c.green : c.text),
        ),
        const SizedBox(height: 6),
        Text('أمسك هاتفك بشكل أفقي مستوٍ للحصول على قراءة دقيقة',
            style: TextStyle(fontSize: 12, color: c.textDim)),
      ],
    );
  }
}
