// Constructor params are named for the public API (httpClient, baseUrl,
// ...), not for the private fields they set (_httpClient, _baseUrl,
// ...) — `this._httpClient` sugar would force callers to use the
// underscored name instead, so this uses a plain initializer list.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/abuse_check.dart';
import '../models/campaign_summary.dart';
import '../models/composed_topics.dart';
import '../models/council.dart';
import '../models/lea.dart';
import '../models/message_intent.dart';
import '../models/message_record.dart';
import '../models/place_match.dart';
import '../models/topic_catalogue.dart';
import 'api_exceptions.dart';

/// One class, every CBAEngine endpoint as a method. Always throws a
/// typed ApiException on failure — never wraps success in a Result type
/// (see the implementation plan's "API client — error handling
/// contract"). Callers needing UI-facing failure *state* (rather than a
/// thrown exception) do that mapping themselves, one layer up.
class ApiClient {
  ApiClient({
    required http.Client httpClient,
    required String baseUrl,
    required String? Function() getToken,
    required void Function() onUnauthorized,
  }) : _httpClient = httpClient,
       _baseUrl = baseUrl,
       _getToken = getToken,
       _onUnauthorized = onUnauthorized;

  final http.Client _httpClient;
  final String _baseUrl;
  final String? Function() _getToken;
  final void Function() _onUnauthorized;

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final uri = Uri.parse('$_baseUrl$path');
    if (queryParameters == null) return uri;
    return uri.replace(queryParameters: queryParameters);
  }

  /// The issues ready for residents, and how every email is laid out around the
  /// resident's text (greeting and sign-off).
  Future<TopicCatalogue> getTopics() async {
    final response = await _getPublic(_uri('/topics'));
    return _decode(response, (json) => TopicCatalogue.fromJson(json as Map<String, dynamic>));
  }

  /// The subject and body for the chosen issues ([issueIds]), written in the
  /// letter [style] (a style id from [getTopics]; left out, the server keeps the
  /// style of the wording already held, or uses its default). Public (no
  /// sign-in) and needs no area: the text never names it, and the resident
  /// reads and edits it before they connect their email. [variants] are wording
  /// already shown (issue id -> wording id, "_subject" -> subject id and
  /// "_intro" -> introduction id): the server keeps them, except a wording in a
  /// different style from the one asked for, and picks at random for the rest.
  Future<ComposedTopics> composeTopics({
    required List<String> issueIds,
    String? style,
    Map<String, String> variants = const {},
  }) async {
    final response = await _postPublic(
      _uri('/topics/compose'),
      jsonBody: jsonEncode({'topics': issueIds, 'style': ?style, 'variants': variants}),
    );
    return _decode(response, (json) => ComposedTopics.fromJson(json as Map<String, dynamic>));
  }

  /// The campaigns ready for residents. Public: no sign-in.
  Future<List<CampaignSummary>> getCampaigns() async {
    final response = await _getPublic(_uri('/campaigns'));
    return _decode(
      response,
      (json) => (json['campaigns'] as List).map((c) => CampaignSummary.fromJson(c as Map<String, dynamic>)).toList(),
    );
  }

  /// The email for a campaign. [variants] (campaign id -> variant id) keeps a
  /// variant already shown; otherwise the server picks one at random.
  Future<ComposedTopics> composeCampaign({required String campaignId, Map<String, String> variants = const {}}) async {
    final response = await _postPublic(
      _uri('/campaigns/$campaignId/compose'),
      jsonBody: jsonEncode({'variants': variants}),
    );
    return _decode(response, (json) => ComposedTopics.fromJson(json as Map<String, dynamic>));
  }

  /// The area(s) a town, village or suburb is in. The text goes in the body, not
  /// the URL, so an address a resident types never reaches an access log.
  Future<PlaceSearchResults> searchPlaces(String query) async {
    final response = await _postPublic(_uri('/places/search'), jsonBody: jsonEncode({'query': query}));
    return _decode(response, (json) => PlaceSearchResults.fromJson(json as Map<String, dynamic>));
  }

  Future<List<Council>> getCouncils() async {
    final response = await _getPublic(_uri('/councils'));
    return _decode(
      response,
      (json) => (json['councils'] as List).map((c) => Council.fromJson(c as Map<String, dynamic>)).toList(),
    );
  }

  Future<List<Lea>> getLeasForCouncil(String councilId) async {
    final response = await _getPublic(_uri('/councils/$councilId/leas'));
    return _decode(
      response,
      (json) => (json['leas'] as List).map((l) => Lea.fromJson(l as Map<String, dynamic>)).toList(),
    );
  }

  Future<List<Lea>> getLeas() async {
    final response = await _getPublic(_uri('/leas'));
    return _decode(
      response,
      (json) => (json['leas'] as List).map((l) => Lea.fromJson(l as Map<String, dynamic>)).toList(),
    );
  }

  /// Asks the server whether the text the resident wrote is abusive. Public (no
  /// sign-in) and needs no area: it is asked as soon as they finish writing. The
  /// server reads the text and keeps nothing of it.
  Future<AbuseCheck> checkMessage({
    required MessageIntent intent,
    required List<String> topics,
    required String subject,
    required String body,
    required String senderName,
    Map<String, String> templateVariants = const {},
  }) async {
    final response = await _postPublic(
      _uri('/messages/check'),
      jsonBody: jsonEncode({
        'intent': intent.apiValue,
        'topics': topics,
        'template_variants': templateVariants,
        'subject': subject,
        'body': body,
        'sender_name': senderName,
      }),
    );
    return _decode(response, (json) => AbuseCheck.fromJson(json as Map<String, dynamic>));
  }

  /// [warningAccepted]: the abuse check questioned this text and the resident
  /// chose to keep it. Without it the server refuses doubtful text.
  Future<MessageRecord> createMessage({
    required String localElectoralArea,
    required MessageIntent intent,
    required List<String> topics,
    required String subject,
    required String body,
    required String senderName,
    Map<String, String> templateVariants = const {},
    bool warningAccepted = false,
  }) async {
    final response = await _postAuthed(
      _uri('/messages'),
      jsonBody: jsonEncode({
        'local_electoral_area': localElectoralArea,
        'intent': intent.apiValue,
        'topics': topics,
        'template_variants': templateVariants,
        'subject': subject,
        'body': body,
        'sender_name': senderName,
        'warning_accepted': warningAccepted,
      }),
    );
    return _decode(response, (json) => MessageRecord.fromJson(json as Map<String, dynamic>));
  }

  Future<MessageRecord> getMessage(String id) async {
    final response = await _getAuthed(_uri('/messages/$id'));
    return _decode(response, (json) => MessageRecord.fromJson(json as Map<String, dynamic>));
  }

  Future<MessageRecord> confirmMessage(String id) async {
    final response = await _postAuthed(_uri('/messages/$id/confirm'));
    return _decode(response, (json) => MessageRecord.fromJson(json as Map<String, dynamic>));
  }

  Future<MessageRecord> sendMessage(String id) async {
    final response = await _postAuthed(_uri('/messages/$id/send'));
    return _decode(response, (json) => MessageRecord.fromJson(json as Map<String, dynamic>));
  }

  Future<String> authorizeEmail({
    required String provider,
    required String clientRedirectUri,
    required String clientState,
  }) async {
    final response = await _getPublic(
      _uri('/email/authorize/$provider', {'client_redirect_uri': clientRedirectUri, 'client_state': clientState}),
    );
    return _decode(response, (json) => json['authorization_url'] as String);
  }

  Future<http.Response> _getPublic(Uri uri) async {
    try {
      return await _httpClient.get(uri);
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  Future<http.Response> _postPublic(Uri uri, {required String jsonBody}) async {
    try {
      return await _httpClient.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonBody);
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  Future<http.Response> _getAuthed(Uri uri) async {
    final token = _requireToken();
    try {
      return await _httpClient.get(uri, headers: {'Authorization': 'Bearer $token'});
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  Future<http.Response> _postAuthed(Uri uri, {String? jsonBody}) async {
    final token = _requireToken();
    final headers = <String, String>{'Authorization': 'Bearer $token'};
    try {
      if (jsonBody != null) {
        headers['Content-Type'] = 'application/json';
        return await _httpClient.post(uri, headers: headers, body: jsonBody);
      }
      return await _httpClient.post(uri, headers: headers);
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  String _requireToken() {
    final token = _getToken();
    if (token == null) throw const UnauthenticatedException();
    return token;
  }

  T _decode<T>(http.Response response, T Function(dynamic json) onSuccess) {
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return onSuccess(decoded);
    }
    if (response.statusCode == 401) {
      _onUnauthorized();
    }
    throw _mapError(response.statusCode, decoded);
  }

  ApiException _mapError(int statusCode, dynamic decoded) {
    final detail = decoded is Map ? decoded['detail'] : null;
    if (detail is List) {
      final errors = detail.map((e) => FieldError.fromJson(e as Map<String, dynamic>)).toList();
      return ValidationException(errors);
    }
    final message = detail is String ? detail : 'Unexpected error (status $statusCode).';
    switch (statusCode) {
      case 400:
        return BadRequestException(message);
      case 401:
        return UnauthorizedException(message);
      case 404:
        return NotFoundException(message);
      case 409:
        return ConflictException(message);
      case 429:
        final availableAt = decoded is Map && decoded['available_at'] is String
            ? DateTime.tryParse(decoded['available_at'] as String)
            : null;
        return RateLimitedException(message, availableAt: availableAt);
      case 503:
        return ServiceUnavailableException(message);
      default:
        return ServerErrorException(message);
    }
  }
}
