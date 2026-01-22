import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  final _supabaseService = SupabaseService();

  Future<List<Map<String, dynamic>>> _getAttendanceHistory() async {
    final registrations = await _supabaseService.getMyRegistrations();
    List<Map<String, dynamic>> history = [];

    for (var reg in registrations) {
      final statusData = await _supabaseService.getAttendanceStatus(
        reg.eventId,
        reg.userId,
      );
      history.add({
        'event': reg.event,
        'status': statusData != null ? statusData['status'] : 'Pending',
      });
    }
    return history;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getAttendanceHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No attendance records found.'));
          }

          final history = snapshot.data!;
          return ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              final event = item['event'];
              final status = item['status'];

              Color statusColor = Colors.grey;
              if (status == 'present') statusColor = Colors.green;
              if (status == 'absent') statusColor = Colors.red;

              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(event?.title ?? 'Unknown Event'),
                  subtitle: Text(
                    'Status: ${status.toUpperCase()}',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
