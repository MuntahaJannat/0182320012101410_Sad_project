import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/registration_model.dart';
import '../../services/supabase_service.dart';

class MyRegistrationsScreen extends StatefulWidget {
  const MyRegistrationsScreen({super.key});

  @override
  State<MyRegistrationsScreen> createState() => _MyRegistrationsScreenState();
}

class _MyRegistrationsScreenState extends State<MyRegistrationsScreen> {
  final _supabaseService = SupabaseService();

  Future<void> _cancelRegistration(String registrationId) async {
    try {
      await _supabaseService.cancelRegistration(registrationId);
      setState(() {});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration cancelled')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Registrations')),
      body: FutureBuilder<List<Registration>>(
        future: _supabaseService.getMyRegistrations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('You have not registered for any events.'));
          }

          final registrations = snapshot.data!;
          return ListView.builder(
            itemCount: registrations.length,
            itemBuilder: (context, index) {
              final reg = registrations[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(reg.event?.title ?? 'Unknown Event'),
                  subtitle: Text('Registered on: ${DateFormat.yMMMd().format(reg.registeredAt)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => _cancelRegistration(reg.id),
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
