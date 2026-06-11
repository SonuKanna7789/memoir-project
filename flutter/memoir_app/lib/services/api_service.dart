import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../models/chitti_models.dart';

class ApiService {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  VoidCallback? _onUnauthorized;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  void setUnauthorizedCallback(VoidCallback callback) {
    _onUnauthorized = callback;
  }

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          await _storage.deleteAll();
          _onUnauthorized?.call();
        }
        handler.next(error);
      },
    ));
  }

  // ── Auth ──

  Future<AuthResponse> register(String fullName, String email, String password) async {
    final response = await _dio.post('/auth/register', data: {
      'fullName': fullName, 'email': email, 'password': password,
    });
    final auth = AuthResponse.fromJson(response.data);
    await _saveAuth(auth);
    return auth;
  }

  Future<AuthResponse> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email, 'password': password,
    });
    final auth = AuthResponse.fromJson(response.data);
    await _saveAuth(auth);
    return auth;
  }

  Future<void> _saveAuth(AuthResponse auth) async {
    await _storage.write(key: 'auth_token', value: auth.token);
    await _storage.write(key: 'user_name', value: auth.fullName);
    await _storage.write(key: 'user_email', value: auth.email);
    await _storage.write(key: 'user_id', value: auth.userId);
  }

  Future<void> logout() async => await _storage.deleteAll();

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null;
  }

  Future<String?> getUserName() async => await _storage.read(key: 'user_name');

  // ── Dashboard ──

  Future<DashboardSummary> getDashboard() async {
    final response = await _dio.get('/dashboard/summary');
    return DashboardSummary.fromJson(response.data);
  }

  Future<List<TimelineItem>> getTimeline() async {
    final response = await _dio.get('/dashboard/timeline');
    return (response.data as List).map((j) => TimelineItem.fromJson(j)).toList();
  }

  Future<List<TimelineItem>> search({String? keyword, int? month, int? year}) async {
    final params = <String, dynamic>{};
    if (keyword != null) params['keyword'] = keyword;
    if (month != null) params['month'] = month;
    if (year != null) params['year'] = year;
    final response = await _dio.get('/dashboard/search', queryParameters: params);
    return (response.data as List).map((j) => TimelineItem.fromJson(j)).toList();
  }

  // ── Memories ──

  Future<List<MemoryItem>> getMemories({MemoryType? type}) async {
    final params = <String, dynamic>{};
    if (type != null) params['type'] = type.name;
    final response = await _dio.get('/memories', queryParameters: params);
    return (response.data as List).map((j) => MemoryItem.fromJson(j)).toList();
  }

  Future<MemoryItem> createMemory(Map<String, dynamic> data) async {
    final response = await _dio.post('/memories', data: data);
    return MemoryItem.fromJson(response.data);
  }

  Future<void> updateMemory(String id, Map<String, dynamic> data) async {
    await _dio.put('/memories/$id', data: data);
  }

  Future<void> deleteMemory(String id) async {
    await _dio.delete('/memories/$id');
  }

  // ── Finance ──

  Future<List<FinanceRecord>> getFinanceRecords({FinanceType? type}) async {
    final params = <String, dynamic>{};
    if (type != null) params['type'] = type.name;
    final response = await _dio.get('/finance', queryParameters: params);
    return (response.data as List).map((j) => FinanceRecord.fromJson(j)).toList();
  }

  Future<FinanceSummary> getFinanceSummary() async {
    final response = await _dio.get('/finance/summary');
    return FinanceSummary.fromJson(response.data);
  }

  Future<FinanceRecord> createFinanceRecord(Map<String, dynamic> data) async {
    final response = await _dio.post('/finance', data: data);
    return FinanceRecord.fromJson(response.data);
  }

  Future<void> updateFinanceRecord(String id, Map<String, dynamic> data) async {
    await _dio.put('/finance/$id', data: data);
  }

  Future<void> deleteFinanceRecord(String id) async {
    await _dio.delete('/finance/$id');
  }

  // ── Health ──

  Future<List<Medicine>> getMedicines({bool? activeOnly}) async {
    final params = <String, dynamic>{};
    if (activeOnly != null) params['activeOnly'] = activeOnly;
    final response = await _dio.get('/health/medicines', queryParameters: params);
    return (response.data as List).map((j) => Medicine.fromJson(j)).toList();
  }

  Future<Medicine> createMedicine(Map<String, dynamic> data) async {
    final response = await _dio.post('/health/medicines', data: data);
    return Medicine.fromJson(response.data);
  }

  Future<void> updateMedicine(String id, Map<String, dynamic> data) async {
    await _dio.put('/health/medicines/$id', data: data);
  }

  Future<void> deleteMedicine(String id) async {
    await _dio.delete('/health/medicines/$id');
  }

  Future<List<EmergencyContact>> getContacts() async {
    final response = await _dio.get('/health/contacts');
    return (response.data as List).map((j) => EmergencyContact.fromJson(j)).toList();
  }

  Future<EmergencyContact> createContact(Map<String, dynamic> data) async {
    final response = await _dio.post('/health/contacts', data: data);
    return EmergencyContact.fromJson(response.data);
  }

  Future<void> updateContact(String id, Map<String, dynamic> data) async {
    await _dio.put('/health/contacts/$id', data: data);
  }

  Future<void> deleteContact(String id) async {
    await _dio.delete('/health/contacts/$id');
  }

  // ── Vault ──

  Future<List<VaultEntry>> getVaultEntries() async {
    final response = await _dio.get('/vault');
    return (response.data as List).map((j) => VaultEntry.fromJson(j)).toList();
  }

  Future<VaultEntry> createVaultEntry(Map<String, dynamic> data) async {
    final response = await _dio.post('/vault', data: data);
    return VaultEntry.fromJson(response.data);
  }

  Future<void> updateVaultEntry(String id, Map<String, dynamic> data) async {
    await _dio.put('/vault/$id', data: data);
  }

  Future<void> deleteVaultEntry(String id) async {
    await _dio.delete('/vault/$id');
  }

  // ── Chitti ──

  Future<ChittiOverview> getChittiOverview() async {
    final response = await _dio.get('/chitti/overview');
    return ChittiOverview.fromJson(response.data);
  }

  Future<List<ChittiGroup>> getChittiGroups() async {
    final response = await _dio.get('/chitti');
    return (response.data as List).map((j) => ChittiGroup.fromJson(j)).toList();
  }

  Future<ChittiGroupDetail> getChittiGroup(String id) async {
    final response = await _dio.get('/chitti/$id');
    return ChittiGroupDetail.fromJson(response.data);
  }

  Future<ChittiGroup> createChittiGroup(Map<String, dynamic> data) async {
    final response = await _dio.post('/chitti', data: data);
    return ChittiGroup.fromJson(response.data);
  }

  Future<void> deleteChittiGroup(String id) async {
    await _dio.delete('/chitti/$id');
  }

  Future<ChittiMember> addChittiMember(String groupId, Map<String, dynamic> data) async {
    final response = await _dio.post('/chitti/$groupId/members', data: data);
    return ChittiMember.fromJson(response.data);
  }

  Future<void> deleteChittiMember(String groupId, String memberId) async {
    await _dio.delete('/chitti/$groupId/members/$memberId');
  }

  Future<ChittiPayment> addChittiPayment(String groupId, Map<String, dynamic> data) async {
    final response = await _dio.post('/chitti/$groupId/payments', data: data);
    return ChittiPayment.fromJson(response.data);
  }

  Future<void> deleteChittiPayment(String groupId, String paymentId) async {
    await _dio.delete('/chitti/$groupId/payments/$paymentId');
  }
}
