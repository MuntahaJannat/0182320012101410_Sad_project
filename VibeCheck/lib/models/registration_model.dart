import 'event_model.dart';

class Registration {
  final String id;
  final String userId;
  final String eventId;
  final DateTime registeredAt;
  final Event? event;

  Registration({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.registeredAt,
    this.event,
  });

  factory Registration.fromJson(Map<String, dynamic> json) {
    return Registration(
      id: json['id'],
      userId: json['user_id'],
      eventId: json['event_id'],
      registeredAt: DateTime.parse(json['registered_at']),
      event: json['events'] != null ? Event.fromJson(json['events']) : null,
    );
  }
}
