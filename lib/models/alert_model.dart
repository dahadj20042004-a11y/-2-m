class AlertModel {
  final String disease;
  final double confidence;
  final String base64Image;
  final DateTime timestamp;

  AlertModel({
    required this.disease,
    required this.confidence,
    required this.base64Image,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'disease': disease,
        'confidence': confidence,
        'base64Image': base64Image,
        'timestamp': timestamp.toIso8601String(),
      };

  factory AlertModel.fromJson(Map<String, dynamic> json) => AlertModel(
        disease: json['disease'],
        confidence: json['confidence'],
        base64Image: json['base64Image'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}
