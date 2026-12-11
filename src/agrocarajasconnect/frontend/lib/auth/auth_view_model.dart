import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/remote/api_client.dart';
import '../profiles/models/account_profile.dart';
import 'session_storage_stub.dart'
    if (dart.library.js_interop) 'session_storage_web.dart';

class PilotSession {
  PilotSession.fromJson(this.json)
    : token = json['access_token'] as String,
      expiresAt = DateTime.parse(json['expires_at'] as String),
      user = json['usuario'] as JsonObject;

  final JsonObject json;
  final String token;
  final DateTime expiresAt;
  final JsonObject user;

  int get id => user['id'] as int;
  String get name => user['nome'] as String;
  int? get eixoId => user['eixo_id'] as int?;

  AccountProfile get profile => AccountProfile.fromApi(user['perfil']);

  bool get isValid => expiresAt.isAfter(DateTime.now());
  bool get isFieldProfile => profile.isFieldProfile;
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel([this._client = const ApiClient()]) {
    final stored = readSession();
    if (stored != null) {
      try {
        final restored = PilotSession.fromJson(
          jsonDecode(stored) as JsonObject,
        );
        if (restored.isValid && restored.isFieldProfile) {
          _session = restored;
        }
      } catch (_) {
        // Invalid or outdated local session data is cleared below.
      }
      if (_session == null) writeSession(null);
    }
  }

  final ApiClient _client;
  PilotSession? _session;
  bool busy = false;
  String? error;

  PilotSession? get session {
    final active = _session;
    return active != null && active.isValid ? active : null;
  }

  ApiClient get api => ApiClient(token: session?.token);

  Future<PilotSession?> login(String identifier, String password) =>
      _authenticate('/login', {'cpf_cnpj': identifier, 'senha': password});

  Future<PilotSession?> register(JsonObject profile) =>
      _authenticate('/perfis', profile);

  Future<List<JsonObject>> registrationAxes() =>
      _client.list('/cadastro/eixos');

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<PilotSession?> _authenticate(String path, JsonObject data) async {
    if (busy) return null;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final response = await _client.post(path, data);
      final signedIn = PilotSession.fromJson(response as JsonObject);
      if (!signedIn.isValid) throw const FormatException('Sessão expirada.');
      final isField = signedIn.isFieldProfile;
      _session = signedIn;
      writeSession(isField ? jsonEncode(signedIn.json) : null);
      return signedIn;
    } on ApiException catch (exception) {
      error = exception.statusCode == 401
          ? 'CPF, CNPJ ou senha inválidos.'
          : exception.message;
      return null;
    } catch (_) {
      error = 'A resposta da API não permitiu abrir uma sessão.';
      return null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void logout() {
    final token = session?.token;
    _session = null;
    error = null;
    writeSession(null);
    notifyListeners();
    if (token != null) unawaited(_revoke(token));
  }

  Future<void> _revoke(String token) async {
    try {
      await ApiClient(token: token).post('/logout', const {});
    } on ApiException {
      // A disconnected device can still clear its local session immediately.
    }
  }
}
