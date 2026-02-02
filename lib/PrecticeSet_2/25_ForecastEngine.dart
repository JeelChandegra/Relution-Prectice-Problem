class ForecastResult {
  final double prediction;
  final double confidence;

  ForecastResult(this.prediction, this.confidence);

  @override
  String toString() {
    return "Predicted Sales: ${prediction.toStringAsFixed(2)}, "
        "Confidence: $confidence";
  }
}

class ForecastEngine {
  ForecastResult forecast(
      List<double> pastSales, {
        int window = 3,
        double seasonalFactor = 1.0,
      }) {
    if (pastSales.isEmpty) {
      throw Exception("Cannot forecast without sales data");
    }

    if (window <= 0) {
      throw Exception("Window size must be greater than 0");
    }

    final effectiveWindow =
    window > pastSales.length ? pastSales.length : window;

    // Step 1: Moving Average
    final recentSales = pastSales.takeLast(effectiveWindow);
    final sum = recentSales.fold(0.0, (a, b) => a + b);
    final average = sum / recentSales.length;

    // Step 2: Seasonal Adjustment
    final adjustedForecast = average * seasonalFactor;

    // Step 3: Confidence Score
    double confidence;
    if (pastSales.length < 5) {
      confidence = 0.4;
    } else if (pastSales.length < 10) {
      confidence = 0.7;
    } else {
      confidence = 0.9;
    }

    return ForecastResult(adjustedForecast, confidence);
  }
}

extension TakeLast<T> on List<T> {
  List<T> takeLast(int n) =>
      skip(length - n < 0 ? 0 : length - n).toList();
}

void main() {
  final engine = ForecastEngine();

  final pastSales = [100.0, 120.0, 130.0, 150.0, 160.0];


  final result = engine.forecast(
    pastSales,
    window: 3,
    seasonalFactor: 1.1,
  );

  print(result);
}
