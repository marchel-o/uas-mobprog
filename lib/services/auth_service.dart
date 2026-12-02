import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<bool> isLoggedIn() async {
    final user = _client.auth.currentUser;
    return user != null && !user.isAnonymous;
  }

  Future<String> currentName() async {
    final name = _client.auth.currentUser?.userMetadata?['name'];
    return name is String ? name : '';
  }

  /// Return null kalau sukses, atau pesan error.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name.trim()},
      );
      if (res.session == null) {
        return 'Akun dibuat. Cek email lo untuk konfirmasi, lalu masuk.';
      }
      return null;
    } on AuthException catch (e) {
      return _pesan(e);
    } catch (_) {
      return 'Tidak bisa terhubung ke server.';
    }
  }

  /// Return null kalau sukses, atau pesan error.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on AuthException catch (e) {
      return _pesan(e);
    } catch (_) {
      return 'Tidak bisa terhubung ke server.';
    }
  }

  Future<void> logout() async {
    await _client.auth.signOut();
    try {
      await _client.auth.signInAnonymously();
    } catch (_) {}
  }

  String _pesan(AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) return 'Email atau sandi salah.';
    if (m.contains('already registered')) return 'Email sudah terdaftar.';
    return e.message;
  }
}