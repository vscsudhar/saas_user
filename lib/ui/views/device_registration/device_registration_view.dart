import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'device_registration_viewmodel.dart';

class DeviceRegistrationView extends StackedView<DeviceRegistrationViewModel> {
  const DeviceRegistrationView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    DeviceRegistrationViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Device Registration',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Authorize this terminal or handheld device to connect to the SaaS platform',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          if (viewModel.errorMessage != null) ...[
            Text(
              viewModel.errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Register Current Device',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: TextEditingController(
                                text: viewModel.deviceName)
                              ..selection = TextSelection.fromPosition(
                                  TextPosition(
                                      offset: viewModel.deviceName.length)),
                            decoration: const InputDecoration(
                              labelText:
                                  'Device Nickname (e.g. Counter 1 iPad)',
                              prefixIcon: Icon(Icons.tablet_android),
                            ),
                            onChanged: viewModel.updateDeviceName,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: viewModel.deviceType,
                            decoration: const InputDecoration(
                              labelText: 'Device Type',
                              prefixIcon: Icon(Icons.settings_cell),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'android',
                                  child: Text('Android Device',
                                      style: TextStyle(color: Colors.white))),
                              DropdownMenuItem(
                                  value: 'ios',
                                  child: Text('iOS Device',
                                      style: TextStyle(color: Colors.white))),
                              DropdownMenuItem(
                                  value: 'windows',
                                  child: Text('Windows Desktop',
                                      style: TextStyle(color: Colors.white))),
                              DropdownMenuItem(
                                  value: 'web',
                                  child: Text('Web Terminal',
                                      style: TextStyle(color: Colors.white))),
                            ],
                            onChanged: (val) =>
                                viewModel.updateDeviceType(val ?? 'web'),
                          ),
                          const SizedBox(height: 24),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Mock Unique Device ID'),
                            subtitle: Text(
                              viewModel.deviceId,
                              style: const TextStyle(
                                  fontFamily: 'monospace', color: Colors.grey),
                            ),
                            leading: const Icon(Icons.vpn_key),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: viewModel.isBusy
                                  ? null
                                  : viewModel.registerDevice,
                              child: viewModel.isBusy
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('AUTHORIZE DEVICE'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // Upper Card: Authorization Status
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Authorization Status',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Icon(
                                    viewModel.registeredDevice != null
                                        ? Icons.verified_user
                                        : Icons.gpp_maybe,
                                    size: 40,
                                    color: viewModel.registeredDevice != null
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        viewModel.registeredDevice != null
                                            ? 'DEVICE REGISTERED'
                                            : 'PENDING REGISTRATION',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color:
                                              viewModel.registeredDevice != null
                                                  ? Colors.green
                                                  : Colors.orange,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        viewModel.registeredDevice != null
                                            ? 'Nick: ${viewModel.registeredDevice!.deviceName}'
                                            : 'Terminal pending authorization',
                                        style: const TextStyle(
                                            color: Colors.grey, fontSize: 11),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                              const Divider(height: 24),
                              if (viewModel.registeredDevice != null) ...[
                                _buildInfoRow(
                                    'Type',
                                    viewModel.registeredDevice!.deviceType
                                        .toUpperCase()),
                                _buildInfoRow(
                                    'Status',
                                    viewModel.registeredDevice!.status
                                        .toUpperCase()),
                              ] else
                                const Text(
                                  'This terminal is not yet registered. Enter a nickname and click Authorize.',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Lower Card: Peripherals
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Wired & Bluetooth Peripherals',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Connect external hardware to this POS terminal',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 11),
                                ),
                                const Divider(height: 20),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: viewModel.peripherals.length,
                                    itemBuilder: (context, index) {
                                      final p = viewModel.peripherals[index];
                                      final isAdded = p['isAdded'] as bool;
                                      final isBluetooth = p['connection']
                                          .toString()
                                          .contains('Bluetooth');

                                      IconData typeIcon = Icons.print;
                                      if (p['type'] == 'scanner') {
                                        typeIcon = Icons.qr_code_scanner;
                                      } else if (p['type'] == 'drawer') {
                                        typeIcon = Icons.inbox;
                                      }

                                      return Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.01),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: isAdded
                                                ? Theme.of(context)
                                                    .primaryColor
                                                    .withOpacity(0.3)
                                                : const Color(0xFF2C2F36),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 16,
                                              backgroundColor: isAdded
                                                  ? Theme.of(context)
                                                      .primaryColor
                                                      .withOpacity(0.1)
                                                  : Colors.white10,
                                              child: Icon(
                                                typeIcon,
                                                size: 16,
                                                color: isAdded
                                                    ? Theme.of(context)
                                                        .primaryColor
                                                    : Colors.grey,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    p['name'] as String,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: isAdded
                                                          ? FontWeight.bold
                                                          : FontWeight.normal,
                                                      color: Colors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        isBluetooth
                                                            ? Icons.bluetooth
                                                            : Icons.usb,
                                                        size: 10,
                                                        color: Colors.grey,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${p['connection']}',
                                                        style: const TextStyle(
                                                          color: Colors.grey,
                                                          fontSize: 10,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            SizedBox(
                                              height: 26,
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: isAdded
                                                      ? Colors.green
                                                          .withOpacity(0.2)
                                                      : Colors.white
                                                          .withOpacity(0.05),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                ),
                                                onPressed: () {
                                                  viewModel
                                                      .togglePeripheralLink(
                                                          p['id']);
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        isAdded
                                                            ? 'Disconnected ${p['name']} from terminal POS!'
                                                            : 'Successfully linked ${p['name']} to terminal POS!',
                                                      ),
                                                      backgroundColor: isAdded
                                                          ? Colors.orange
                                                          : Colors.green,
                                                    ),
                                                  );
                                                },
                                                child: Text(
                                                  isAdded ? 'Linked' : 'Link',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: isAdded
                                                        ? Colors.green
                                                        : Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  DeviceRegistrationViewModel viewModelBuilder(BuildContext context) =>
      DeviceRegistrationViewModel()..init();

  @override
  void onViewModelReady(DeviceRegistrationViewModel viewModel) {
    viewModel.init();
  }
}
