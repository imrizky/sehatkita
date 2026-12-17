import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class AppProvider extends ChangeNotifier {
  AppProvider(this.api);
  final ApiService api;
  bool loading = false;
  bool darkMode = false;
  bool themeChosen = false;
  String textSize = 'normal';
  String? error;
  Map<String, dynamic>? user;
  Map<String, dynamic>? dashboard;
  List<dynamic> members = [];
  String? activeProfileId;
  List<dynamic> records = [];
  double get textScale =>
      switch (textSize) { 'besar' => 1.2, 'sangat_besar' => 1.4, _ => 1.0 };
  Future<bool> restore() async {
    try {
      final token = await api.readToken();
      textSize = await api.readPreference('text_size') ?? 'normal';
      final theme = await api.readPreference('dark_mode');
      themeChosen = theme != null;
      darkMode = theme == 'true';
      activeProfileId = await api.readPreference('active_profile');
      api.activeProfileId = activeProfileId;
      notifyListeners();
      if (token == null) return false;
      await loadProfile();
      await loadMembers();
      return true;
    } catch (_) {
      await api.clearToken();
      return false;
    }
  }

  Future<void> loadProfile() async {
    final r = await api.request('profil');
    user = Map<String, dynamic>.from(r['data'] as Map);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await api.request('login',
          method: 'POST',
          auth: false,
          body: {'email': email, 'password': password});
      await api.saveToken(r['data']['token'] as String);
      user = Map<String, dynamic>.from(r['data']['user'] as Map);
      await loadMembers();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> register(Map<String, dynamic> payload) async {
    await api.request('register', method: 'POST', auth: false, body: payload);
  }

  Future<void> logout() async {
    try {
      if (await api.readToken() != null) {
        await api.request('logout', method: 'POST');
      }
    } catch (_) {}
    await api.clearToken();
    user = null;
    dashboard = null;
    members = [];
    activeProfileId = null;
    api.activeProfileId = null;
    notifyListeners();
  }

  Future<void> loadMembers() async {
    final r = await api.request('anggota');
    members = (r['data'] as List?) ?? [];
    if (members.isNotEmpty &&
        !members.any((m) => m['id'].toString() == activeProfileId)) {
      activeProfileId = members.first['id'].toString();
      api.activeProfileId = activeProfileId;
      await api.savePreference('active_profile', activeProfileId!);
    }
    notifyListeners();
  }

  Future<void> selectMember(String id) async {
    activeProfileId = id;
    api.activeProfileId = id;
    await api.savePreference('active_profile', id);
    dashboard = null;
    await loadDashboard();
    notifyListeners();
  }

  Future<void> addMember(Map<String, dynamic> payload) async {
    await api.request('anggota', method: 'POST', body: payload);
    await loadMembers();
  }

  Future<void> updateMember(int id, Map<String, dynamic> payload) async {
    await api.request('anggota/$id', method: 'PUT', body: payload);
    await loadMembers();
    await loadDashboard();
  }

  Future<void> removeMember(int id) async {
    await api.request('anggota/$id', method: 'DELETE');
    if (activeProfileId == '$id') activeProfileId = null;
    await loadMembers();
    await loadDashboard();
  }

  Future<void> setTextSize(String value) async {
    textSize = value;
    await api.savePreference('text_size', value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    themeChosen = true;
    await api.savePreference('dark_mode', '$value');
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    final r = await api.request('dashboard');
    dashboard = Map<String, dynamic>.from(r['data'] as Map);
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> payload) async {
    await api.request('profil', method: 'PUT', body: payload);
    await loadProfile();
  }

  Future<void> loadRecords(String route) async {
    final r = await api.request(route);
    records = (r['data'] as List?) ?? [];
    notifyListeners();
  }

  Future<void> createRecord(String route, Map<String, dynamic> payload) async {
    await api.request(route, method: 'POST', body: payload);
    await loadRecords(route);
  }

  Future<void> deleteRecord(String route, int id) async {
    await api.request('$route/$id', method: 'DELETE');
    await loadRecords(route);
  }

  Future<void> markMedicationTaken(int id) async {
    await api.request('pengingat-obat/$id/sudah-diminum', method: 'POST');
    await loadRecords('pengingat-obat');
  }

  Future<void> deleteAccount(String password) async {
    await api.request('akun', method: 'DELETE', body: {'password': password});
    await logout();
  }
}
