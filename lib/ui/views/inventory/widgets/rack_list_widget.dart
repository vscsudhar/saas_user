import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/ui/views/inventory/inventory_viewmodel.dart';
import 'add_edit_rack_dialog.dart';

class RackListWidget extends StatelessWidget {
  final InventoryViewModel viewModel;

  const RackListWidget({
    Key? key,
    required this.viewModel,
  }) : super(key: key);

  void _openAddEditRack(BuildContext context, {RackModel? rack}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditRackDialog(
        rack: rack,
        onSave: viewModel.saveRack,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search & Add Controls
        Row(
          children: [
            Expanded(
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText:
                      'Search warehouse storage by Zone, Shelf, or Bin...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                ),
                onChanged: viewModel.setRackSearch,
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () => _openAddEditRack(context),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add Storage Bin'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // List Grid View
        Expanded(
          child: viewModel.racks.isEmpty
              ? _buildEmptyState()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 1000
                        ? 4
                        : constraints.maxWidth > 700
                            ? 3
                            : 2;
                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.5,
                      ),
                      itemCount: viewModel.racks.length,
                      itemBuilder: (context, index) {
                        final rack = viewModel.racks[index];
                        return _buildRackCard(context, rack, theme);
                      },
                    );
                  },
                ),
        ),

        // Pagination controls
        if (viewModel.racks.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${viewModel.racks.length} of ${viewModel.rackTotal} Storage locations',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: viewModel.rackPage > 1
                        ? () => viewModel.changeRackPage(-1)
                        : null,
                  ),
                  Text(
                    'Page ${viewModel.rackPage} of ${viewModel.rackTotalPages}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed: viewModel.rackPage < viewModel.rackTotalPages
                        ? () => viewModel.changeRackPage(1)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shelves, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No Storage Locations Configured',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Configure your store or warehouse layout in Zone -> Shelf -> Bin layout.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildRackCard(BuildContext context, RackModel rack, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E2024),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2F36)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header showing Zone and actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border:
                      Border.all(color: theme.primaryColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.grid_view_rounded,
                        size: 14, color: theme.primaryColor),
                    const SizedBox(width: 6),
                    Text(
                      'Zone: ${rack.zone}',
                      style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: Colors.blueAccent, size: 18),
                    onPressed: () => _openAddEditRack(context, rack: rack),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    tooltip: 'Edit Rack',
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent, size: 18),
                    onPressed: () => _confirmDelete(context, rack),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    tooltip: 'Delete Rack',
                  ),
                ],
              )
            ],
          ),
          const Spacer(),

          // Details: Shelf & Bin
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SHELF',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      rack.shelf,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const VerticalDivider(color: Color(0xFF2C2F36), width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('BIN POSITION',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      rack.bin,
                      style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, RackModel rack) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Delete Storage Location',
              style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to delete Storage location "${rack.displayName}"? This will fail if products are mapped here.',
            style: const TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                viewModel.deleteRack(rack.id);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
