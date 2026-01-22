import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class EventParticipantsScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;
  const EventParticipantsScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<EventParticipantsScreen> createState() =>
      _EventParticipantsScreenState();
}

class _EventParticipantsScreenState extends State<EventParticipantsScreen> {
  final _supabaseService = SupabaseService();

  Future<void> _toggleAttendance(String userId, String currentStatus) async {
    final newStatus = currentStatus == 'present' ? 'absent' : 'present';
    await _supabaseService.markAttendance(widget.eventId, userId, newStatus);
    // No setState here - let FutureBuilder refresh naturally
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Participants: ${widget.eventTitle}')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _supabaseService.getParticipants(widget.eventId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No participants yet.'));
          }

          final participants = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () =>
                Future.delayed(Duration.zero, () => setState(() {})),
            child: ListView.builder(
              itemCount: participants.length,
              itemBuilder: (context, index) {
                final p = participants[index];
                final user = p['users'] ?? {};
                final userId = user['id']?.toString() ?? '';
                final userName = user['name']?.toString() ?? 'Unknown';
                final email = user['email']?.toString() ?? '';

                return FutureBuilder<Map<String, dynamic>?>(
                  future: _supabaseService.getAttendanceStatus(
                    widget.eventId,
                    userId,
                  ),
                  builder: (context, statusSnapshot) {
                    final statusData = statusSnapshot.data;
                    final status =
                        statusData?['status']?.toString() ?? 'absent';
                    final isPresent = status == 'present';

                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text(userName),
                        subtitle: Text(email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$status'.toUpperCase(),
                              style: TextStyle(
                                color: isPresent ? Colors.green : Colors.red,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: isPresent,
                              onChanged: (_) =>
                                  _toggleAttendance(userId, status),
                              activeTrackColor: Colors.green,
                              inactiveTrackColor: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
