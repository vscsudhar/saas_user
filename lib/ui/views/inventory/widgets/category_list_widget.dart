import 'package:flutter/material.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/ui/views/inventory/inventory_viewmodel.dart';
import 'add_edit_category_dialog.dart';

class CategoryListWidget extends StatelessWidget {
  final InventoryViewModel viewModel;

  const CategoryListWidget({
    Key? key,
    required this.viewModel,
  }) : super(key: key);

  void _openAddEditCategory(BuildContext context, {CategoryModel? category}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditCategoryDialog(
        category: category,
        allCategories: viewModel.allDropdownCategories,
        onSave: viewModel.saveCategory,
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
                  hintText: 'Search categories by name...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                ),
                onChanged: viewModel.setCategorySearch,
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () => _openAddEditCategory(context),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add Category'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // List Grid View
        Expanded(
          child: viewModel.categories.isEmpty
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
                        childAspectRatio: 1.1,
                      ),
                      itemCount: viewModel.categories.length,
                      itemBuilder: (context, index) {
                        final category = viewModel.categories[index];
                        return _buildCategoryCard(context, category, theme);
                      },
                    );
                  },
                ),
        ),

        // Pagination controls
        if (viewModel.categories.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${viewModel.categories.length} of ${viewModel.categoryTotal} Categories',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: viewModel.categoryPage > 1
                        ? () => viewModel.changeCategoryPage(-1)
                        : null,
                  ),
                  Text(
                    'Page ${viewModel.categoryPage} of ${viewModel.categoryTotalPages}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed:
                        viewModel.categoryPage < viewModel.categoryTotalPages
                            ? () => viewModel.changeCategoryPage(1)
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
          Icon(Icons.category_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No Categories Found',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Create category folders to organize your inventory products.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
      BuildContext context, CategoryModel category, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E2024),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2F36)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner/Image
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (category.image.isNotEmpty)
                  Image.network(
                    category.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildFallbackImage(theme),
                  )
                else
                  _buildFallbackImage(theme),

                // Status Badge overlay
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: category.status == 'active'
                          ? Colors.green.withOpacity(0.9)
                          : Colors.grey.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      category.status.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Parent category badge
                if (category.parentCategoryName != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Text(
                      'Sub of: ${category.parentCategoryName}',
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  const Text(
                    'Root Category',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),

                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.blueAccent, size: 20),
                      onPressed: () =>
                          _openAddEditCategory(context, category: category),
                      tooltip: 'Edit Category',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 20),
                      onPressed: () => _confirmDelete(context, category),
                      tooltip: 'Delete Category',
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFallbackImage(ThemeData theme) {
    return Container(
      color: theme.primaryColor.withOpacity(0.1),
      child: Icon(
        Icons.category_outlined,
        size: 36,
        color: theme.primaryColor,
      ),
    );
  }

  void _confirmDelete(BuildContext context, CategoryModel category) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Delete Category',
              style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to delete category "${category.name}"? This action cannot be undone.',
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
                viewModel.deleteCategory(category.id);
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
