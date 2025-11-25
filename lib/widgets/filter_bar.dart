import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/app_model.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';

/// Filter bar widget for filtering app list
class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController controller = Get.find<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          _buildSearchBar(context, isDark, controller),
          const SizedBox(height: 12),

          // Filter chips row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() => Row(
              children: [
                // Status filters
                ...AppFilter.values.map((filter) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildFilterChip(
                    context,
                    filter.label,
                    controller.currentFilter.value == filter,
                    () => controller.setFilter(filter),
                    isDark,
                  ),
                )),

                // Divider
                Container(
                  width: 1,
                  height: 24,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),

                // Category filters
                ...AppCategory.values.map((category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildCategoryChip(
                    context,
                    category,
                    controller.categoryFilter.value == category,
                    () => controller.setCategoryFilter(
                      controller.categoryFilter.value == category ? null : category,
                    ),
                    isDark,
                  ),
                )),
              ],
            )),
          ),

          // Active filters summary
          Obx(() {
            final hasFilters = controller.currentFilter.value != AppFilter.all ||
                controller.categoryFilter.value != null ||
                controller.searchQuery.value.isNotEmpty;

            if (!hasFilters) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Text(
                    'Showing ${controller.filteredApps.length} of ${controller.totalAppCount} apps',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      controller.setFilter(AppFilter.all);
                      controller.setCategoryFilter(null);
                      controller.clearSearch();
                    },
                    icon: const Icon(Icons.clear_all, size: 16),
                    label: const Text('Clear filters'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 200.ms);
          }),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark, AppController controller) {
    return TextField(
      controller: controller.searchController,
      focusNode: controller.searchFocusNode,
      onChanged: controller.onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search apps by name or package...',
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
            ? IconButton(
                onPressed: controller.clearSearch,
                icon: const Icon(Icons.close, size: 18),
                tooltip: 'Clear search',
              )
            : const SizedBox.shrink()),
        filled: true,
        fillColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
    bool isDark,
  ) {
    return AnimatedContainer(
      duration: AppTheme.animationFast,
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
        selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
        checkmarkColor: AppColors.primaryTeal,
        side: BorderSide(
          color: isSelected
              ? AppColors.primaryTeal
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        labelStyle: TextStyle(
          color: isSelected
              ? AppColors.primaryTeal
              : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 13,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    AppCategory category,
    bool isSelected,
    VoidCallback onTap,
    bool isDark,
  ) {
    final color = _getCategoryColor(category);

    return AnimatedContainer(
      duration: AppTheme.animationFast,
      child: FilterChip(
        label: Text(category.label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
        selectedColor: color.withValues(alpha: 0.2),
        checkmarkColor: color,
        side: BorderSide(
          color: isSelected ? color : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        labelStyle: TextStyle(
          color: isSelected
              ? color
              : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 13,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Color _getCategoryColor(AppCategory category) {
    switch (category) {
      case AppCategory.google:
        return AppColors.categoryGoogle;
      case AppCategory.samsung:
        return AppColors.categorySamsung;
      case AppCategory.social:
        return AppColors.categorySocial;
      case AppCategory.system:
        return AppColors.categorySystem;
      case AppCategory.carrier:
        return AppColors.categoryCarrier;
      case AppCategory.microsoft:
        return AppColors.accentPurple;
      case AppCategory.facebook:
        return AppColors.categorySocial;
      case AppCategory.amazon:
        return AppColors.accentOrange;
      case AppCategory.other:
        return AppColors.categoryOther;
    }
  }
}

/// Compact filter bar for smaller layouts
class FilterBarCompact extends StatelessWidget {
  const FilterBarCompact({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController controller = Get.find<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Search field (compact)
          Expanded(
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: controller.searchController,
                focusNode: controller.searchFocusNode,
                onChanged: controller.onSearchChanged,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search apps...',
                  hintStyle: const TextStyle(fontSize: 13),
                  prefixIcon: const Icon(Icons.search, size: 18),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Filter dropdown
          Obx(() => PopupMenuButton<AppFilter>(
            initialValue: controller.currentFilter.value,
            onSelected: controller.setFilter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.filter_list, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    controller.currentFilter.value.label,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
            itemBuilder: (context) => AppFilter.values.map((filter) {
              return PopupMenuItem(
                value: filter,
                child: Row(
                  children: [
                    if (controller.currentFilter.value == filter)
                      Icon(Icons.check, size: 16, color: AppColors.primaryTeal)
                    else
                      const SizedBox(width: 16),
                    const SizedBox(width: 8),
                    Text(filter.label),
                  ],
                ),
              );
            }).toList(),
          )),
        ],
      ),
    );
  }
}

