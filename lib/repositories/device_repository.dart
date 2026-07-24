import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

class DeviceModel {
  final String id;
  final String deviceId;
  final String deviceName;
  final String deviceType;
  final String status;
  final DateTime lastActiveAt;

  DeviceModel({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    required this.status,
    required this.lastActiveAt,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] ?? json['_id'] ?? '',
      deviceId: json['deviceId'] ?? '',
      deviceName: json['deviceName'] ?? '',
      deviceType: json['deviceType'] ?? '',
      status: json['status'] ?? 'active',
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.parse(json['lastActiveAt'])
          : DateTime.now(),
    );
  }
}

class DeviceRepository {
  final _apiClient = locator<ApiClient>();

  Future<DeviceModel> registerDevice({
    required String deviceId,
    required String deviceName,
    required String deviceType,
    String? deviceToken,
  }) async {
    final payload = {
      'deviceId': deviceId,
      'deviceName': deviceName,
      'deviceType': deviceType,
    };
    if (deviceToken != null && deviceToken.isNotEmpty) {
      payload['deviceToken'] = deviceToken;
    }

    final response =
        await _apiClient.post('/customer/users/device/register', payload);
    if (response['success'] == true) {
      return DeviceModel.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to register device');
    }
  }
}
