import 'dart:convert';

import 'package:dio/dio.dart';

import '../../domain/parsing.dart';
import 'parser_contract.dart';

/// Calls the VoiceLedger proxy (Cloudflare Worker → Hugging Face) and
/// validates the response through [ParserContract]. Throws
/// [ParserUnavailable] when the proxy cannot be reached or the model is
/// still loading, so the caller can fall back to [LocalEntryParser].
class OnlineEntryParser implements EntryParser {
  OnlineEntryParser({
    required this.proxyBaseUrl,
    this.appSecret,
    Dio? dio,
  }) : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 60),
              sendTimeout: const Duration(seconds: 10),
            ));

  /// The full URL of the Cloudflare Worker, e.g.
  /// `https://voiceledger-proxy.<you>.workers.dev`.
  final String proxyBaseUrl;

  /// Optional shared secret that the worker checks. Keeps crawlers out.
  final String? appSecret;

  final Dio _dio;

  @override
  Future<ParseResult> parse(ParseRequest request) async {
    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        proxyBaseUrl,
        data: {
          'transcript': request.transcript,
          'locale': request.locale,
          'currency': request.currency,
          'known_parties': request.knownParties,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            if (appSecret != null) 'Authorization': 'Bearer $appSecret',
          },
        ),
      );
    } on DioException catch (e) {
      // Network errors, timeouts, DNS failures → offline fallback.
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        throw ParserUnavailable(e.message);
      }

      // HTTP errors from the proxy.
      final status = e.response?.statusCode;
      if (status == 503) {
        // Model is loading on HF — tell the caller to retry later.
        throw const ParserUnavailable('model_loading');
      }
      if (status == 429) {
        throw const ParserUnavailable('rate_limited');
      }

      // 4xx / 5xx that aren't transient → let PendingQueue count the attempt.
      throw FormatException(
        'Proxy returned HTTP $status: ${e.response?.data}',
      );
    }

    // The proxy already validates basic shape, but ParserContract does the
    // thorough field-level check that protects the database.
    final Object? json;
    if (response.data is String) {
      json = jsonDecode(response.data as String);
    } else {
      json = response.data;
    }

    return ParserContract.decode(json);
  }
}
