import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryModel {
  final String id;
  final DateTime date;
  final String condition;
  final int score;

  HistoryModel({
    required this.id,
    required this.date,
    required this.condition,
    required this.score,
  });

  factory HistoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HistoryModel(
      id: doc.id,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      condition: data['condition'] ?? 'Unknown',
      score: data['score'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'condition': condition,
      'score': score,
    };
  }
}
