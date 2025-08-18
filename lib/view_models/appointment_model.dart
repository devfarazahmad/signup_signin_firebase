import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String? id;
  final String userId;
  final String title;
  final String description;
  final DateTime dateTime;
  final String status;

  Appointment({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.dateTime,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'status': status,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map, String id) {
    return Appointment(
      id: id,
      userId: map['userId'],
      title: map['title'],
      description: map['description'],
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      status: map['status'],
    );
  }
}