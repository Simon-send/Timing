import 'dart:math' as math;

class LinearRegression {
  const LinearRegression({
    required this.slope,
    required this.intercept,
    required this.correlation,
  });

  final double slope;
  final double intercept;
  final double correlation;

  double get rSquared => correlation * correlation;

  double predict(double x) => slope * x + intercept;
}

/// Update centered sums as each pair arrives. Subtracting the squares of
/// total race times loses precision when finish times differ by milliseconds.
LinearRegression? linearRegression(Iterable<(int, int)> samples) {
  var count = 0;
  var meanX = 0.0, meanY = 0.0;
  var varianceX = 0.0, varianceY = 0.0, covariance = 0.0;
  for (final (x, y) in samples) {
    count++;
    final dx = x - meanX;
    final dy = y - meanY;
    meanX += dx / count;
    meanY += dy / count;
    varianceX += dx * (x - meanX);
    varianceY += dy * (y - meanY);
    covariance += dx * (y - meanY);
  }
  if (count < 2 || varianceX <= 0 || varianceY <= 0) return null;
  final slope = covariance / varianceX;
  final correlation = covariance / math.sqrt(varianceX * varianceY);
  if (!correlation.isFinite) return null;
  return LinearRegression(
    slope: slope,
    intercept: meanY - slope * meanX,
    correlation: correlation.clamp(-1.0, 1.0),
  );
}
