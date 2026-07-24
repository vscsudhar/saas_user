import 'dart:io';
import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/device_repository.dart';
import 'package:stacked_services/stacked_services.dart';

class DeviceRegistrationViewModel extends BaseViewModel {
  final _deviceRepository = locator<DeviceRepository>();
  final _dialogService = locator<DialogService>();

  DeviceModel? _registeredDevice;
  DeviceModel? get registeredDevice => _registeredDevice;

  String deviceId =
      'DEV-XYZ-12345'; // Hardcoded mock UUID for simulator/desktop consistency
  String deviceName = '';
  String deviceType = 'web'; // Default fallback

  String? errorMessage;

  void init() {
    // Attempt to guess current device details
    try {
      if (Platform.isAndroid) {
        deviceType = 'android';
        deviceName = 'Android Emulator / Phone';
      } else if (Platform.isIOS) {
        deviceType = 'ios';
        deviceName = 'iOS Simulator / iPhone';
      } else if (Platform.isWindows) {
        deviceType = 'windows';
        deviceName = 'Windows Workstation';
      } else {
        deviceType = 'web';
        deviceName = 'Web Browser Client';
      }
    } catch (_) {
      // In web environment Platform check throws error
      deviceType = 'web';
      deviceName = 'Web Browser Client';
    }
    notifyListeners();
  }

  void updateDeviceName(String val) {
    deviceName = val;
    notifyListeners();
  }

  void updateDeviceType(String val) {
    deviceType = val;
    notifyListeners();
  }

  Future<void> registerDevice() async {
    if (deviceName.isEmpty) {
      errorMessage = 'Device Name is required';
      notifyListeners();
      return;
    }

    setBusy(true);
    errorMessage = null;
    notifyListeners();

    try {
      final device = await _deviceRepository.registerDevice(
        deviceId: deviceId,
        deviceName: deviceName,
        deviceType: deviceType,
      );

      _registeredDevice = device;

      await _dialogService.showDialog(
        title: 'Success',
        description:
            'This device "${device.deviceName}" has been registered successfully.',
      );
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  // --- EXTERNAL PERIPHERALS SECTION ---
  final List<Map<String, dynamic>> peripherals = [
    {
      'id': 'p1',
      'name': 'Epson TM-T20III (Thermal Receipt Printer)',
      'type': 'printer',
      'connection': 'USB Wired',
      'isAdded': false,
    },
    {
      'id': 'p2',
      'name': 'Sunmi NS010 (Bluetooth Handheld Barcode Scanner)',
      'type': 'scanner',
      'connection': 'Bluetooth Paired',
      'isAdded': false,
    },
    {
      'id': 'p3',
      'name': 'Bixolon SPP-R200III (Mobile Bluetooth Receipt Printer)',
      'type': 'printer',
      'connection': 'Bluetooth Paired',
      'isAdded': false,
    },
    {
      'id': 'p4',
      'name': 'Generic Heavy Duty Cash Drawer (24V)',
      'type': 'drawer',
      'connection': 'Wired RJ11',
      'isAdded': false,
    },
  ];

  void togglePeripheralLink(String id) {
    final idx = peripherals.indexWhere((p) => p['id'] == id);
    if (idx >= 0) {
      peripherals[idx]['isAdded'] = !peripherals[idx]['isAdded'];
      notifyListeners();
    }
  }
}
