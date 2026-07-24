import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';
import 'package:saas_user/utils/sse_helper.dart';

// --- DATA MODELS ---

class TicketMessage {
  final String senderId;
  final String senderName;
  final String senderType; // super_admin, admin_user, company_user
  final String message;
  final DateTime createdAt;

  TicketMessage({
    required this.senderId,
    required this.senderName,
    required this.senderType,
    required this.message,
    required this.createdAt,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> json) {
    return TicketMessage(
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? 'System',
      senderType: json['senderType'] ?? 'company_user',
      message: json['message'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderType': senderType,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class SupportTicket {
  final String id;
  final String ticketNo;
  final String companyId;
  final String companyName;
  final String subject;
  final String description;
  final String priority; // low, medium, high
  final String status; // open, in_progress, resolved, closed
  final List<TicketMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  SupportTicket({
    required this.id,
    required this.ticketNo,
    required this.companyId,
    required this.companyName,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final List rawMsgs = json['messages'] ?? [];
    return SupportTicket(
      id: json['_id'] ?? json['id'] ?? '',
      ticketNo: json['ticketNo'] ?? '',
      companyId: json['companyId'] ?? '',
      companyName: json['companyName'] ?? '',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'open',
      messages: rawMsgs.map((e) => TicketMessage.fromJson(e)).toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }
}

class FeedbackModel {
  final String id;
  final String companyId;
  final String companyName;
  final int rating;
  final String comment;
  final bool isFeatured;
  final DateTime createdAt;

  FeedbackModel({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.rating,
    required this.comment,
    required this.isFeatured,
    required this.createdAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['_id'] ?? json['id'] ?? '',
      companyId: json['companyId'] ?? '',
      companyName: json['companyName'] ?? '',
      rating: json['rating'] ?? 5,
      comment: json['comment'] ?? '',
      isFeatured: json['isFeatured'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}

// --- REPOSITORY ---

class SupportRepository {
  final _apiClient = locator<ApiClient>();

  Future<List<SupportTicket>> getTickets() async {
    final response = await _apiClient.get('/support/tickets');
    if (response['success'] == true) {
      final List raw = response['data'] ?? [];
      return raw.map((e) => SupportTicket.fromJson(e)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load support tickets');
    }
  }

  Future<SupportTicket> createTicket({
    required String subject,
    required String description,
    required String priority,
  }) async {
    final response = await _apiClient.post('/support/tickets', {
      'subject': subject,
      'description': description,
      'priority': priority,
    });
    if (response['success'] == true) {
      return SupportTicket.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to create support ticket');
    }
  }

  Future<SupportTicket> replyToTicket(String ticketId, String message) async {
    final response = await _apiClient.post('/support/tickets/$ticketId/reply', {
      'message': message,
    });
    if (response['success'] == true) {
      return SupportTicket.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to post reply');
    }
  }

  Future<List<FeedbackModel>> getFeedbacks() async {
    final response = await _apiClient.get('/support/feedback');
    if (response['success'] == true) {
      final List raw = response['data'] ?? [];
      return raw.map((e) => FeedbackModel.fromJson(e)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to load feedbacks');
    }
  }

  Future<FeedbackModel> submitFeedback({
    required int rating,
    required String comment,
  }) async {
    final response = await _apiClient.post('/support/feedback', {
      'rating': rating,
      'comment': comment,
    });
    if (response['success'] == true) {
      return FeedbackModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to submit feedback');
    }
  }

  Stream<SupportTicket> listenToTicketEvents() {
    final token = _apiClient.authToken ?? '';
    final baseUrl = _apiClient.baseUrl;
    return listenToSSEEvents('/support/tickets/events', token, baseUrl);
  }
}
