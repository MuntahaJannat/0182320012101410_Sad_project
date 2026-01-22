import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';
import '../models/user_model.dart';

class SupabaseService {
  final _supabase = Supabase.instance.client;
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  Future<void> signUp(
    String email,
    String password,
    String name,
    String role,
  ) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );
    await _supabase.from('users').insert({
      'id': response.user?.id,
      'email': email,
      'name': name,
      'role': role,
    });
  }

  Future<void> signIn(String email, String password) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    _currentUser = null;
  }

  Future<AppUser?> getUserProfile(String userId) async {
    try {
      final data = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (data == null) return null;
      return AppUser.fromJson(data);
    } catch (e) {
      print('Profile lookup error: $e');
      return null;
    }
  }

  Future<List<Event>> getEvents() async {
    final data = await _supabase.from('events').select().order('date');
    return data.map((json) => Event.fromJson(json)).toList();
  }

  Future<void> createEvent(
    String title,
    String description,
    DateTime date,
    String time,
    String location,
  ) async {
    await _supabase.from('events').insert({
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'time': time,
      'location': location,
      'created_by': _supabase.auth.currentUser?.id,
    });
  }

  Future<void> updateEvent(String id, Map<String, dynamic> updates) async {
    await _supabase.from('events').update(updates).eq('id', id);
  }

  Future<void> deleteEvent(String id) async {
    await _supabase.from('events').delete().eq('id', id);
  }

  Future<List<Registration>> getMyRegistrations() async {
    final userId = _supabase.auth.currentUser?.id ?? '';
    final data = await _supabase
        .from('registrations')
        .select('*, events(*)')
        .eq('user_id', userId)
        .order('registered_at', ascending: false);
    return data.map((json) => Registration.fromJson(json)).toList();
  }

  Future<void> registerForEvent(String eventId) async {
    await _supabase.from('registrations').insert({
      'user_id': _supabase.auth.currentUser?.id,
      'event_id': eventId,
    });
  }

  Future<void> cancelRegistration(String registrationId) async {
    await _supabase.from('registrations').delete().eq('id', registrationId);
  }

  Future<List<Map<String, dynamic>>> getParticipants(String eventId) async {
    return await _supabase
        .from('registrations')
        .select('*, users(name, email)')
        .eq('event_id', eventId);
  }

  Future<void> markAttendance(
    String eventId,
    String userId,
    String status,
  ) async {
    await _supabase.from('attendance').upsert({
      'event_id': eventId,
      'user_id': userId,
      'status': status,
    });
  }

  Future<Map<String, dynamic>?> getAttendanceStatus(
    String eventId,
    String userId,
  ) async {
    final data = await _supabase
        .from('attendance')
        .select()
        .eq('event_id', eventId)
        .eq('user_id', userId)
        .maybeSingle();
    return data;
  }
}
