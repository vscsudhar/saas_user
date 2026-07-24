import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'package:saas_user/repositories/support_repository.dart';

Stream<SupportTicket> listenToSSEEvents(
    String path, String token, String baseUrl) {
  final controller = StreamController<SupportTicket>();

  String fullUrl = baseUrl;
  if (fullUrl.endsWith('/')) {
    fullUrl = fullUrl.substring(0, fullUrl.length - 1);
  }
  final endpoint = '$fullUrl$path?token=$token';

  final eventSource = html.EventSource(endpoint);

  eventSource.onMessage.listen((html.MessageEvent event) {
    try {
      final rawData = event.data?.toString();
      if (rawData != null && rawData.isNotEmpty) {
        final payload = jsonDecode(rawData);
        final ticketJson = payload['data'];
        if (ticketJson != null) {
          controller.add(SupportTicket.fromJson(ticketJson));
        }
      }
    } catch (_) {}
  });

  eventSource.onError.listen((_) {
    // EventSource automatically handles reconnection on web
  });

  controller.onCancel = () {
    eventSource.close();
  };

  return controller.stream;
}
