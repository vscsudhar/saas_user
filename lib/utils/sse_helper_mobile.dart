import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';
import 'package:saas_user/repositories/support_repository.dart';

Stream<SupportTicket> listenToSSEEvents(
    String path, String token, String baseUrl) async* {
  final apiClient = locator<ApiClient>();

  try {
    final response = await apiClient.cleanDio.get(
      path,
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
        receiveTimeout: Duration.zero,
        sendTimeout: Duration.zero,
      ),
    );

    final Stream<List<int>> stream = response.data.stream.cast<List<int>>();
    final lineStream =
        stream.transform(utf8.decoder).transform(const LineSplitter());

    await for (final line in lineStream) {
      if (line.startsWith('data: ')) {
        final rawJson = line.substring(6).trim();
        if (rawJson.isNotEmpty) {
          try {
            final payload = jsonDecode(rawJson);
            final ticketJson = payload['data'];
            if (ticketJson != null) {
              yield SupportTicket.fromJson(ticketJson);
            }
          } catch (_) {}
        }
      }
    }
  } catch (e) {
    rethrow;
  }
}
