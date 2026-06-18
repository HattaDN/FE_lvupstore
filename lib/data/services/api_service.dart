import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/utils/storage_helper.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 15);

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  Future<Map<String, String>> _authHeaders() async {
    final token = await StorageHelper.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _connectionError(Object e) => {
        'status': 0,
        'message': 'Gagal terhubung ke server. Pastikan backend sudah berjalan di localhost:3000.',
        'data': e.toString(),
      };

  // ─── Safe HTTP wrappers (web-compatible, no dart:io) ─────────────────────────

  Future<Map<String, dynamic>> _safeGet(Uri uri,
      {Map<String, String>? headers}) async {
    try {
      final res =
          await http.get(uri, headers: headers).timeout(_timeout);
      return jsonDecode(res.body);
    } on TimeoutException {
      return {'status': 0, 'message': 'Request timeout. Server tidak merespons.', 'data': 'timeout'};
    } catch (e) {
      return _connectionError(e);
    }
  }

  Future<Map<String, dynamic>> _safePost(Uri uri,
      {Map<String, String>? headers, Object? body}) async {
    try {
      final res = await http
          .post(uri, headers: headers, body: body)
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on TimeoutException {
      return {'status': 0, 'message': 'Request timeout.', 'data': 'timeout'};
    } catch (e) {
      return _connectionError(e);
    }
  }

  Future<Map<String, dynamic>> _safePut(Uri uri,
      {Map<String, String>? headers, Object? body}) async {
    try {
      final res = await http
          .put(uri, headers: headers, body: body)
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on TimeoutException {
      return {'status': 0, 'message': 'Request timeout.', 'data': 'timeout'};
    } catch (e) {
      return _connectionError(e);
    }
  }

  Future<Map<String, dynamic>> _safePatch(Uri uri,
      {Map<String, String>? headers, Object? body}) async {
    try {
      final res = await http
          .patch(uri, headers: headers, body: body)
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on TimeoutException {
      return {'status': 0, 'message': 'Request timeout.', 'data': 'timeout'};
    } catch (e) {
      return _connectionError(e);
    }
  }

  Future<Map<String, dynamic>> _safeDelete(Uri uri,
      {Map<String, String>? headers}) async {
    try {
      final res = await http
          .delete(uri, headers: headers)
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on TimeoutException {
      return {'status': 0, 'message': 'Request timeout.', 'data': 'timeout'};
    } catch (e) {
      return _connectionError(e);
    }
  }

  // ─── Auth ────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String username, String password) =>
      _safePost(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

  Future<Map<String, dynamic>> register(
          String username, String email, String password) =>
      _safePost(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {'username': username, 'email': email, 'password': password}),
      );

  // ─── Profile ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getProfile() async {
    final h = await _authHeaders();
    return _safeGet(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.profile}'),
        headers: h);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePut(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.profile}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> getProfileStats() async {
    final h = await _authHeaders();
    return _safeGet(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.profileStats}'),
        headers: h);
  }

  // ─── Categories ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getCategories() =>
      _safeGet(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.categories}'));

  Future<Map<String, dynamic>> createCategory(
      Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePost(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.categories}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> updateCategory(
      int id, Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePut(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.categoryById(id)}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> deleteCategory(int id) async {
    final h = await _authHeaders();
    return _safeDelete(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.categoryById(id)}'),
      headers: h,
    );
  }

  // ─── Products ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getProducts() =>
      _safeGet(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.products}'));

  Future<Map<String, dynamic>> getProductById(int id) =>
      _safeGet(Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.productById(id)}'));

  Future<Map<String, dynamic>> createProduct(
      Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePost(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.products}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> updateProduct(
      int id, Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePut(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.productById(id)}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> deleteProduct(int id) async {
    final h = await _authHeaders();
    return _safeDelete(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.productById(id)}'),
      headers: h,
    );
  }

  // ─── Payment Methods ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getPaymentMethods() =>
      _safeGet(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.payments}'));

  Future<Map<String, dynamic>> getPaymentMethodsAdmin() async {
    final h = await _authHeaders();
    return _safeGet(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.paymentsAdmin}'),
        headers: h);
  }

  Future<Map<String, dynamic>> createPaymentMethod(
      Map<String, dynamic> data) async {
    try {
      final token = await StorageHelper.getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.payments}'),
      );
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      data.forEach((key, value) {
        if (value != null) request.fields[key] = value.toString();
      });
      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      return jsonDecode(response.body);
    } on TimeoutException {
      return {'status': 0, 'message': 'Request timeout.', 'data': 'timeout'};
    } catch (e) {
      return _connectionError(e);
    }
  }

  // ─── Transactions ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> checkout(Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePost(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.checkout}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> getMyTransactions() async {
    final h = await _authHeaders();
    return _safeGet(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.myTransactions}'),
        headers: h);
  }

  Future<Map<String, dynamic>> getTransactionById(int id) async {
    final h = await _authHeaders();
    return _safeGet(
      Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.transactionById(id)}'),
      headers: h,
    );
  }

  Future<Map<String, dynamic>> getAdminTransactions(
      {String? paymentStatus, String? deliveryStatus}) async {
    final h = await _authHeaders();
    final queryParams = <String, String>{};
    if (paymentStatus != null) queryParams['payment_status'] = paymentStatus;
    if (deliveryStatus != null)
      queryParams['delivery_status'] = deliveryStatus;
    final uri = Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.adminTransactions}')
        .replace(
            queryParameters: queryParams.isNotEmpty ? queryParams : null);
    return _safeGet(uri, headers: h);
  }

  Future<Map<String, dynamic>> updateTransactionStatus(
      int id, Map<String, dynamic> data) async {
    final h = await _authHeaders();
    return _safePatch(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.updateTransactionStatus(id)}'),
      headers: h,
      body: jsonEncode(data),
    );
  }

  Future<Map<String, dynamic>> getTransactionStats() async {
    final h = await _authHeaders();
    return _safeGet(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.adminTransactionStats}'),
      headers: h,
    );
  }

  Future<List<int>?> exportTransactionsExcel() async {
    try {
      final h = await _authHeaders();
      final res = await http
          .get(
            Uri.parse(
                '${ApiConstants.baseUrl}${ApiConstants.adminExportExcel}'),
            headers: h,
          )
          .timeout(_timeout);
      if (res.statusCode == 200) return res.bodyBytes;
      return null;
    } catch (_) {
      return null;
    }
  }
}
