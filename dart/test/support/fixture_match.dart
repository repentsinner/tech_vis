import 'dart:convert';

/// Absolute tolerance on every golden-vector number, in the function's own
/// units. Every recorded value comes from 64-bit math.
///
/// Trigonometric functions are not correctly rounded, and each platform's
/// math library rounds some results differently in the last bit. A
/// fixture therefore records a function to this tolerance, not to the
/// digit.
const vectorTolerance = 1e-9;

/// Whether the JSON texts [a] and [b] record the same fixture: the same
/// structure, keys, strings and booleans, and numbers within
/// [vectorTolerance] of each other.
///
/// Returns false when either text is not JSON.
bool fixturesMatch(String a, String b) {
  final Object? left;
  final Object? right;
  try {
    left = jsonDecode(a);
    right = jsonDecode(b);
  } on FormatException {
    return false;
  }
  return _match(left, right);
}

bool _match(Object? a, Object? b) => switch ((a, b)) {
  (final num x, final num y) => (x - y).abs() <= vectorTolerance,
  (final List<dynamic> x, final List<dynamic> y) =>
    x.length == y.length &&
        [for (var i = 0; i < x.length; i++) i].every((i) => _match(x[i], y[i])),
  (final Map<String, dynamic> x, final Map<String, dynamic> y) =>
    x.length == y.length &&
        x.keys.every((k) => y.containsKey(k) && _match(x[k], y[k])),
  (num() || List<dynamic>() || Map<String, dynamic>(), _) => false,
  (_, num() || List<dynamic>() || Map<String, dynamic>()) => false,
  _ => a == b,
};
