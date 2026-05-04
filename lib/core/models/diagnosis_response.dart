class DiagnosisResponse {
  final String prediction;
  final double confidence;
  final DiagnosisDetails details;

  DiagnosisResponse({
    required this.prediction,
    required this.confidence,
    required this.details,
  });

  factory DiagnosisResponse.fromJson(Map<String, dynamic> json) {
    return DiagnosisResponse(
      prediction: json['prediction'] ?? 'Unknown',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      details: DiagnosisDetails.fromJson(json['details'] ?? {}),
    );
  }
}

class DiagnosisDetails {
  final String description;
  final String treatment;
  final String advice;
  final String medication;

  DiagnosisDetails({
    required this.description,
    required this.treatment,
    required this.advice,
    required this.medication,
  });

  factory DiagnosisDetails.fromJson(Map<String, dynamic> json) {
    return DiagnosisDetails(
      description: json['description'] ?? 'No description available.',
      treatment: json['treatment'] ?? 'No treatment info available.',
      advice: json['advice'] ?? 'No advice available.',
      medication: json['medication'] ?? 'No medication info available.',
    );
  }
}
