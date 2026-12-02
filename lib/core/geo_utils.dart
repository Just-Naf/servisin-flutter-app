import 'dart:math';

class GeoUtils {
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Rumus Haversine (R = 6371 km) sesuai Algo-5.1 DPPL
  static double hitungJarakKm(double lat1, double lon1, double lat2, double lon2) {
    const double r = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180.0;
    final dLon = (lon2 - lon1) * pi / 180.0;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180.0) * cos(lat2 * pi / 180.0) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  /// Menghasilkan Geohash 10 karakter sesuai Algo-3.3 DPPL
  static String encodeGeohash(double lat, double lon, {int precision = 10}) {
    double minLat = -90, maxLat = 90, minLon = -180, maxLon = 180;
    bool isEven = true;
    int bit = 0, ch = 0;
    final buf = StringBuffer();
    while (buf.length < precision) {
      if (isEven) {
        final mid = (minLon + maxLon) / 2;
        if (lon >= mid) { ch |= (1 << (4 - bit)); minLon = mid; } else { maxLon = mid; }
      } else {
        final mid = (minLat + maxLat) / 2;
        if (lat >= mid) { ch |= (1 << (4 - bit)); minLat = mid; } else { maxLat = mid; }
      }
      isEven = !isEven;
      if (bit < 4) { bit++; } else { buf.write(_base32[ch]); bit = 0; ch = 0; }
    }
    return buf.toString();
  }
}