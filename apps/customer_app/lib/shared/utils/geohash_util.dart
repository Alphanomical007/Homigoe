import 'dart:math' as math;

/// Represents a geohash range for Firestore prefix querying.
class GeoHashRange {
  GeoHashRange(this.start, this.end);

  final String start;
  final String end;
}

/// Utility helpers for encoding geohashes and producing bounding ranges for
/// spatial queries.
class GeoHashUtils {
  GeoHashUtils._();

  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';
  static const Map<String, List<String>> _neighbors = {
    'n': ['p0r21436x8zb9dcf5h7kjnmqesgutwvy', 'bc01fg45238967deuvhjyznpkmstqrwx'],
    's': ['14365h7k9dcfesgujnmqp0r2twvyx8zb', '238967debc01fg45kmstqrwxuvhjyznp'],
    'e': ['bc01fg45238967deuvhjyznpkmstqrwx', 'p0r21436x8zb9dcf5h7kjnmqesgutwvy'],
    'w': ['238967debc01fg45kmstqrwxuvhjyznp', '14365h7k9dcfesgujnmqp0r2twvyx8zb'],
  };

  static const Map<String, List<String>> _borders = {
    'n': ['prxz', 'bcfguvyz'],
    's': ['028b', '0145hjnp'],
    'e': ['bcfguvyz', 'prxz'],
    'w': ['0145hjnp', '028b'],
  };

  /// Encodes the provided [latitude] and [longitude] into a geohash with the
  /// desired [precision].
  static String encode(double latitude, double longitude, {int precision = 9}) {
    final latRange = [-90.0, 90.0];
    final lngRange = [-180.0, 180.0];

    final buffer = StringBuffer();
    var isEven = true;
    var bit = 0;
    var ch = 0;

    while (buffer.length < precision) {
      if (isEven) {
        final mid = (lngRange[0] + lngRange[1]) / 2;
        if (longitude > mid) {
          ch |= 1 << (4 - bit);
          lngRange[0] = mid;
        } else {
          lngRange[1] = mid;
        }
      } else {
        final mid = (latRange[0] + latRange[1]) / 2;
        if (latitude > mid) {
          ch |= 1 << (4 - bit);
          latRange[0] = mid;
        } else {
          latRange[1] = mid;
        }
      }

      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }

    return buffer.toString();
  }

  /// Computes the set of geohash ranges covering a circle of given [radiusKm]
  /// around [latitude] and [longitude].
  static List<GeoHashRange> queryBounds(
    double latitude,
    double longitude,
    double radiusKm,
  ) {
    final precision = _precisionForRadius(radiusKm);
    final centerHash = encode(latitude, longitude, precision: precision);
    final neighbors = _neighborsFor(centerHash);
    final hashes = <String>{centerHash, ...neighbors};

    return hashes
        .map((hash) => GeoHashRange(hash, '$hash~'))
        .toList(growable: false);
  }

  static List<String> _neighborsFor(String geohash) {
    final north = _adjacent(geohash, 'n');
    final south = _adjacent(geohash, 's');
    final east = _adjacent(geohash, 'e');
    final west = _adjacent(geohash, 'w');

    return <String>[
      north,
      south,
      east,
      west,
      _adjacent(north, 'e'),
      _adjacent(north, 'w'),
      _adjacent(south, 'e'),
      _adjacent(south, 'w'),
    ];
  }

  static String _adjacent(String geohash, String direction) {
    if (geohash.isEmpty) return geohash;

    final last = geohash[geohash.length - 1];
    final type = geohash.length % 2;
    var base = geohash.substring(0, geohash.length - 1);
    final border = _borders[direction]![type];
    if (border.contains(last) && base.isNotEmpty) {
      base = _adjacent(base, direction);
    }
    final neighbor = _neighbors[direction]![type];
    final index = neighbor.indexOf(last);
    final nextChar = index != -1 ? _base32[index] : _base32[0];
    return '$base$nextChar';
  }

  static int _precisionForRadius(double radiusKm) {
    if (radiusKm > 2500) return 3;
    if (radiusKm > 625) return 4;
    if (radiusKm > 78) return 5;
    if (radiusKm > 20) return 6;
    if (radiusKm > 2.4) return 7;
    if (radiusKm > 0.61) return 8;
    return 9;
  }

  /// Calculates the great-circle distance between two points in kilometres.
  static double distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a =
        (math.sin(dLat / 2) * math.sin(dLat / 2)) +
            (math.sin(dLon / 2) * math.sin(dLon / 2) * math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)));
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) => degrees * (math.pi / 180);
}
