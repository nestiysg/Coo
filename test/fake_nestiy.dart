import 'dart:convert';

import 'package:coo/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A stand-in for nestiy.com's `api/auth.php` and `api/coo.php`, with the same answers
/// (including the 409 "conflict" when another phone saved first).
class FakeNestiy {
  final users = <String, Map<String, dynamic>>{}; // email -> user
  final passwords = <String, String>{};
  final tokens = <String, String>{}; // token -> email
  Map<String, dynamic>? cooData;
  int cooUpdatedAt = 0;
  int saves = 0;
  final List<String> clientHeaders = [];
  int _ids = 0;

  late final http.Client client = MockClient((req) async {
    clientHeaders.add(req.headers['X-Nestiy-Client'] ?? '');
    final action = req.url.queryParameters['action'];
    final endpoint = req.url.pathSegments.last;
    final body = req.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(req.body) as Map<String, dynamic>;
    final email = tokens[req.headers['X-Nestiy-Token']];
    http.Response out(Object o, [int code = 200]) => http.Response(
      jsonEncode(o),
      code,
      headers: {'content-type': 'application/json'},
    );

    if (endpoint == 'auth.php') {
      switch (action) {
        case 'register':
          final e = body['email'] as String;
          if (users.containsKey(e)) {
            return out({
              'ok': false,
              'error': 'An account with this email already exists.',
            }, 409);
          }
          users[e] = {
            'id': ++_ids,
            'email': e,
            'name': '',
            'country': body['country'] ?? '',
          };
          passwords[e] = body['password'] as String;
          return _signedIn(out, e);
        case 'login':
          final e = body['email'] as String;
          if (passwords[e] != body['password']) {
            return out({
              'ok': false,
              'error': 'Incorrect email or password.',
            }, 401);
          }
          return _signedIn(out, e);
        case 'me':
          return out({'ok': true, 'user': email == null ? null : users[email]});
        case 'update_name':
          users[email]!['name'] = body['name'];
          return out({'ok': true, 'user': users[email]});
        case 'update_country':
          users[email]!['country'] = body['country'];
          return out({'ok': true, 'user': users[email]});
        case 'logout':
          return out({'ok': true});
      }
    }
    if (endpoint == 'coo.php') {
      if (email == null) {
        return out({'ok': false, 'error': 'Please log in.'}, 401);
      }
      switch (action) {
        case 'get':
          return out({'ok': true, 'data': cooData, 'updatedAt': cooUpdatedAt});
        case 'save':
          if (cooData != null && body['baseUpdatedAt'] != cooUpdatedAt) {
            return out({
              'ok': false,
              'code': 'conflict',
              'error': 'Changed on another device.',
              'updatedAt': cooUpdatedAt,
              'data': cooData,
            }, 409);
          }
          cooData = (body['data'] as Map).cast<String, dynamic>();
          cooUpdatedAt += 1000;
          saves++;
          return out({'ok': true, 'updatedAt': cooUpdatedAt});
      }
    }
    return out({'ok': false, 'error': 'Unknown action.'}, 404);
  });

  http.Response _signedIn(
    http.Response Function(Object, [int]) out,
    String email,
  ) {
    final t = 'token-${tokens.length + 1}';
    tokens[t] = email;
    return out({'ok': true, 'token': t, 'user': users[email]});
  }

  /// Another phone saves to the same account.
  void saveFromOtherPhone(Map<String, dynamic> data) {
    cooData = data;
    cooUpdatedAt += 1000;
  }
}

class MemoryTokenStore implements TokenStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String token) async => value = token;
  @override
  Future<void> delete() async => value = null;
}
