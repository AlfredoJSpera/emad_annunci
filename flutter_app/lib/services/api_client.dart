import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/application.dart';
import '../models/job.dart';
import 'session_store.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({SessionStore? sessionStore, http.Client? client})
    : _sessionStore = sessionStore ?? const SessionStore(),
      _client = client ?? http.Client();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  final SessionStore _sessionStore;
  final http.Client _client;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<Map<String, String>> _headers({bool authenticated = false}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated) {
      final token = await _sessionStore.readToken();
      if (token == null) throw const ApiException('Accedi per continuare.');
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  dynamic _decode(http.Response response) {
    dynamic body;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        body = null;
      }
    }
    if (response.statusCode >= 400) {
      final detail = body is Map<String, dynamic> ? body['detail'] : null;
      throw ApiException(
        detail is String
            ? detail
            : 'Errore di comunicazione (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  Future<dynamic> _jsonRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    headers['Content-Type'] = 'application/json';
    final request = http.Request(method, _uri(path))..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    try {
      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);
      if (authenticated && response.statusCode == 401) {
        await _sessionStore.clear();
      }
      return _decode(response);
    } on http.ClientException {
      throw const ApiException(
        'Server non raggiungibile. Controlla rete e indirizzo API.',
      );
    }
  }

  Future<List<Job>> fetchJobs() async {
    final response = await _client.get(
      _uri('/jobs'),
      headers: await _headers(),
    );
    final data = _decode(response) as List<dynamic>;
    return data
        .map((item) => Job.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Job> fetchJob(int id) async {
    final response = await _client.get(
      _uri('/jobs/$id'),
      headers: await _headers(),
    );
    return Job.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<void> registerCompany({
    required String companyName,
    required String email,
    required String password,
  }) async {
    await _jsonRequest(
      'POST',
      '/auth/register',
      body: {'company_name': companyName, 'email': email, 'password': password},
    );
  }

  Future<void> login({required String email, required String password}) async {
    final response = await _jsonRequest(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    ) as Map<String, dynamic>;
    await _sessionStore.saveToken(response['access_token'] as String);
  }

  Future<Job> createJob({
    required String title,
    required String description,
  }) async {
    final response = await _jsonRequest(
      'POST',
      '/jobs',
      authenticated: true,
      body: {'title': title, 'description': description},
    ) as Map<String, dynamic>;
    return Job.fromJson(response);
  }

  Future<List<Job>> fetchMyJobs() async {
    final response = await _jsonRequest(
      'GET',
      '/companies/me/jobs',
      authenticated: true,
    ) as List<dynamic>;
    return response
        .map((item) => Job.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<JobApplication>> fetchApplications(int jobId) async {
    final response = await _jsonRequest(
      'GET',
      '/jobs/$jobId/applications',
      authenticated: true,
    ) as List<dynamic>;
    return response
        .map((item) => JobApplication.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> submitApplication({
    required int jobId,
    required String firstName,
    required String lastName,
    required String email,
    required Uint8List cvBytes,
    required String filename,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      _uri('/jobs/$jobId/applications'),
    );
    request.headers['Accept'] = 'application/json';
    request.fields.addAll({
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
    });
    request.files.add(
      http.MultipartFile.fromBytes(
        'cv',
        cvBytes,
        filename: filename,
        contentType: MediaType('application', 'pdf'),
      ),
    );
    try {
      final streamed = await _client.send(request);
      _decode(await http.Response.fromStream(streamed));
    } on http.ClientException {
      throw const ApiException(
        'Server non raggiungibile. Controlla rete e indirizzo API.',
      );
    }
  }

  Future<Uint8List> downloadCv(int applicationId) async {
    final response = await _client.get(
      _uri('/applications/$applicationId/cv'),
      headers: await _headers(authenticated: true),
    );
    if (response.statusCode == 401) await _sessionStore.clear();
    if (response.statusCode >= 400) _decode(response);
    return response.bodyBytes;
  }
}
