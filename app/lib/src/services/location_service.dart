import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../prefs.dart';

/// نتيجة التحديد التلقائي للموقع.
class LocationResult {
  final bool success;
  final String cityName; // اسم المدينة المكتشف (قد يكون فارغاً)
  final String error;

  const LocationResult(this.success, this.cityName, this.error);
}

/// يحدد الموقع الحالي بدقة، ويحوّله لاسم مدينة، ويحفظه في وضع GPS.
Future<LocationResult> useCurrentLocation(AppPrefs prefs) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult(
          false, '', 'خدمة الموقع مغلقة — فعّل GPS من إعدادات الهاتف');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return const LocationResult(
          false, '', 'إذن الموقع مرفوض — اسمح به أو اختر مدينتك يدوياً');
    }

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );

    // وضع GPS: نمسح الاختيار اليدوي ونحفظ الإحداثيات الطازجة.
    await prefs.setCityName('');
    await prefs.setCoords(pos.latitude, pos.longitude);

    // تحويل الإحداثيات لاسم مدينة (للعرض فقط).
    var city = '';
    try {
      final places = await Geocoding()
          .placemarkFromCoordinates(pos.latitude, pos.longitude)
          .timeout(const Duration(seconds: 12));
      if (places.isNotEmpty) {
        final p = places.first;
        for (final part in [
          p.locality,
          p.subAdministrativeArea,
          p.administrativeArea,
        ]) {
          if (part != null && part.trim().isNotEmpty) {
            city = part.trim();
            break;
          }
        }
      }
    } catch (_) {}
    await prefs.setDetectedCity(city);

    return LocationResult(true, city, '');
  } catch (e) {
    return LocationResult(false, '', 'تعذر تحديد الموقع: تحقق من GPS');
  }
}
