import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';
  String? _authToken;

  ApiService();

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    
    return headers;
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final errorBody = json.decode(response.body);
      throw Exception(errorBody['message'] ?? 'Request failed');
    }
  }

  // Auth endpoints
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers,
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  // Product endpoints
  Future<Map<String, dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getProduct(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  // Order endpoints
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: _headers,
      body: json.encode(orderData),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getOrder(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/$id'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateOrderStatus(int id, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/orders/$id/status'),
      headers: _headers,
      body: json.encode({'status': status}),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getOrdersWithFilters({
    String? status,
    String? paymentStatus,
    String? dateFrom,
    String? dateTo,
  }) async {
    final queryParams = <String, String>{};
    if (status != null) queryParams['status'] = status;
    if (paymentStatus != null) queryParams['payment_status'] = paymentStatus;
    if (dateFrom != null) queryParams['date_from'] = dateFrom;
    if (dateTo != null) queryParams['date_to'] = dateTo;

    final uri = Uri.parse('$baseUrl/orders').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateOrder(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/orders/$id'),
      headers: _headers,
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  // Report endpoints
  Future<Map<String, dynamic>> getDailyReport() async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports/daily'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getWeeklyReport() async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports/weekly'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getSummaryReport() async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports/summary'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getDailyReportWithDate(String date) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports/daily?date=$date'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getWeeklyReportWithWeekStart(String weekStart) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports/weekly?week_start=$weekStart'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  // E-invoice endpoints
  Future<Map<String, dynamic>> generateEInvoice(int orderId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/einvoice/generate'),
      headers: _headers,
      body: json.encode({'order_id': orderId}),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> submitEInvoice(int invoiceId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/einvoice/$invoiceId/submit'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getEInvoiceStatus(int invoiceId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/einvoice/$invoiceId/status'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> retryEInvoiceSubmission(int invoiceId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/einvoice/$invoiceId/retry'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getEInvoices() async {
    final response = await http.get(
      Uri.parse('$baseUrl/einvoice'),
      headers: _headers,
    );
    return _handleResponse(response);
  }
}