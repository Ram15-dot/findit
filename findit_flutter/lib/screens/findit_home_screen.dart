import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:findit_client/findit_client.dart';

import '../client.dart';
import '../theme/findit_theme.dart';
import '../widgets/item_card.dart';
import '../widgets/report_item_dialog.dart';

/// Server-backed filter options mapped directly to `client.item.listItems`.
enum ItemFilter {
  all(label: 'All'),
  lost(label: 'Lost', reportType: 'lost'),
  found(label: 'Found', reportType: 'found'),
  open(label: 'Open', status: 'open'),
  recovered(label: 'Recovered', status: 'recovered');

  const ItemFilter({required this.label, this.reportType, this.status});

  final String label;
  final String? reportType;
  final String? status;
}

/// Primary campus lost & found board backed by `client.item.*`.
class FindItHomeScreen extends StatefulWidget {
  const FindItHomeScreen({super.key});

  @override
  State<FindItHomeScreen> createState() => _FindItHomeScreenState();
}

class _FindItHomeScreenState extends State<FindItHomeScreen> {
  static const double _maxContentWidth = 1000;
  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  ItemFilter _selectedFilter = ItemFilter.all;
  List<LostFoundItem> _items = const <LostFoundItem>[];
  bool _isLoading = true;
  bool _hasLoadedOnce = false;
  String? _errorMessage;
  int _requestGeneration = 0;

  final Set<int> _recoveringIds = <int>{};
  final Set<int> _deletingIds = <int>{};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearchTextChanged);
    unawaited(_loadItems(initialLoad: true));
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController
      ..removeListener(_handleSearchTextChanged)
      ..dispose();
    super.dispose();
  }

  void _handleSearchTextChanged() {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      unawaited(_loadItems());
    });
  }

  void _triggerImmediateSearch() {
    _searchDebounce?.cancel();
    unawaited(_loadItems());
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    if (_searchController.text.isEmpty) {
      unawaited(_loadItems());
      return;
    }
    _searchController.removeListener(_handleSearchTextChanged);
    _searchController.clear();
    _searchController.addListener(_handleSearchTextChanged);
    setState(() {});
    unawaited(_loadItems());
  }

  void _selectFilter(ItemFilter filter) {
    if (_selectedFilter == filter) {
      unawaited(_loadItems());
      return;
    }
    setState(() => _selectedFilter = filter);
    unawaited(_loadItems());
  }

  void _resetFiltersAndSearch() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_handleSearchTextChanged);
    _searchController.clear();
    _searchController.addListener(_handleSearchTextChanged);
    setState(() => _selectedFilter = ItemFilter.all);
    unawaited(_loadItems());
  }

  Future<void> _loadItems({bool initialLoad = false}) async {
    final requestId = ++_requestGeneration;
    final query = _searchController.text.trim();
    final filter = _selectedFilter;

    if (!initialLoad) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await client.item.listItems(
        reportType: filter.reportType,
        status: filter.status,
        searchQuery: query.isEmpty ? null : query,
      );

      if (!mounted || requestId != _requestGeneration) return;
      setState(() {
        _items = results;
        _isLoading = false;
        _hasLoadedOnce = true;
      });
    } catch (error) {
      if (!mounted || requestId != _requestGeneration) return;
      setState(() {
        _isLoading = false;
        _hasLoadedOnce = true;
        _errorMessage = formatErrorMessage(error);
      });
    }
  }

  Future<void> _openReportDialog(String initialReportType) async {
    final theme = FindItTheme.build(Theme.of(context).brightness);
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Theme(
        data: theme,
        child: ReportItemDialog(initialReportType: initialReportType),
      ),
    );

    if (!mounted || created != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted successfully.')),
    );
    await _loadItems();
  }

  Future<void> _markRecovered(LostFoundItem item) async {
    final id = item.id;
    if (id == null || _recoveringIds.contains(id)) return;

    setState(() {
      _recoveringIds.add(id);
      _errorMessage = null;
    });

    try {
      await client.item.markRecovered(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marked "${item.title}" as recovered.')),
      );
      await _loadItems();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Failed to mark item as recovered: '
            '${formatErrorMessage(error)}';
      });
    } finally {
      if (mounted) {
        setState(() => _recoveringIds.remove(id));
      }
    }
  }

  Future<void> _confirmAndDelete(LostFoundItem item) async {
    final id = item.id;
    if (id == null || _deletingIds.contains(id)) return;

    final theme = FindItTheme.build(Theme.of(context).brightness);
    final palette = theme.extension<FindItColors>()!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Theme(
          data: theme,
          child: AlertDialog(
            title: Text(
              'Delete Report?',
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            content: Text(
              'Remove "${item.title}" permanently from the campus board?',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.inkMuted,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.lostAccent,
                  foregroundColor: palette.onAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _deletingIds.add(id);
      _errorMessage = null;
    });

    try {
      final deleted = await client.item.deleteItem(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted
                ? 'Deleted "${item.title}".'
                : 'Item was already removed on the server.',
          ),
        ),
      );
      await _loadItems();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to delete item: ${formatErrorMessage(error)}';
      });
    } finally {
      if (mounted) {
        setState(() => _deletingIds.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = FindItTheme.build(Theme.of(context).brightness);

    return Theme(
      data: theme,
      child: Builder(
        builder: (themedContext) {
          final palette = FindItColors.of(themedContext);
          return Scaffold(
            backgroundColor: palette.canvas,
            body: SafeArea(
              child: Column(
                children: [
                  _FindItHeader(
                    maxWidth: _maxContentWidth,
                    onReportLost: () => _openReportDialog('lost'),
                    onReportFound: () => _openReportDialog('found'),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadItems,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _maxContentWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _SearchAndFilterPanel(
                                  searchController: _searchController,
                                  selectedFilter: _selectedFilter,
                                  isLoading: _isLoading,
                                  hasLoadedOnce: _hasLoadedOnce,
                                  resultCount: _items.length,
                                  onSearchSubmit: _triggerImmediateSearch,
                                  onClearSearch: _clearSearch,
                                  onFilterSelected: _selectFilter,
                                  onRefresh: _loadItems,
                                ),
                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 16),
                                  _ErrorBanner(
                                    message: _errorMessage!,
                                    onRetry: _loadItems,
                                  ),
                                ],
                                const SizedBox(height: 16),
                                if (_isLoading && _items.isNotEmpty) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      minHeight: 3,
                                      color: palette.foundAccent,
                                      backgroundColor: palette.surfaceSubtle,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                _buildContent(themedContext, palette),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, FindItColors palette) {
    final textTheme = Theme.of(context).textTheme;

    if (_isLoading && _items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: palette.foundAccent),
            const SizedBox(height: 16),
            Text(
              'Loading campus reports...',
              style: textTheme.bodyMedium?.copyWith(color: palette.inkMuted),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      final hasFilters =
          _selectedFilter != ItemFilter.all ||
          _searchController.text.trim().isNotEmpty;

      if (_errorMessage != null && !hasFilters) {
        return const SizedBox.shrink();
      }

      return _EmptyState(
        hasFilters: hasFilters,
        onClearFilters: _resetFiltersAndSearch,
        onReportLost: () => _openReportDialog('lost'),
        onReportFound: () => _openReportDialog('found'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < _items.length; index++) ...[
          ItemCard(
            key: ValueKey<Object>(_items[index].id ?? 'item-$index'),
            item: _items[index],
            isRecovering: _recoveringIds.contains(_items[index].id),
            isDeleting: _deletingIds.contains(_items[index].id),
            onMarkRecovered: () => _markRecovered(_items[index]),
            onDelete: () => _confirmAndDelete(_items[index]),
          ),
          if (index < _items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _FindItHeader extends StatelessWidget {
  const _FindItHeader({
    required this.maxWidth,
    required this.onReportLost,
    required this.onReportFound,
  });

  final double maxWidth;
  final VoidCallback onReportLost;
  final VoidCallback onReportFound;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: palette.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 720;

                final brand = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: palette.ink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.travel_explore_rounded,
                        color: palette.surface,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'FindIt — Campus Lost & Found',
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: isCompact ? 19 : 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                );

                final actions = Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: onReportLost,
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.lostAccent,
                        foregroundColor: palette.onAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      icon: const Icon(Icons.search_off_rounded, size: 18),
                      label: const Text('Report Lost Item'),
                    ),
                    FilledButton.icon(
                      onPressed: onReportFound,
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.foundAccent,
                        foregroundColor: palette.onAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      icon: const Icon(Icons.inventory_2_outlined, size: 18),
                      label: const Text('Report Found Item'),
                    ),
                  ],
                );

                if (isCompact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [brand, const SizedBox(height: 12), actions],
                  );
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: brand),
                    const SizedBox(width: 16),
                    actions,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchAndFilterPanel extends StatelessWidget {
  const _SearchAndFilterPanel({
    required this.searchController,
    required this.selectedFilter,
    required this.isLoading,
    required this.hasLoadedOnce,
    required this.resultCount,
    required this.onSearchSubmit,
    required this.onClearSearch,
    required this.onFilterSelected,
    required this.onRefresh,
  });

  final TextEditingController searchController;
  final ItemFilter selectedFilter;
  final bool isLoading;
  final bool hasLoadedOnce;
  final int resultCount;
  final VoidCallback onSearchSubmit;
  final VoidCallback onClearSearch;
  final ValueChanged<ItemFilter> onFilterSelected;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasText = searchController.text.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 520;
              final searchField = TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearchSubmit(),
                decoration: InputDecoration(
                  hintText: 'Search by title, description, or location...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: palette.inkMuted,
                  ),
                ),
              );

              final searchButton = FilledButton.icon(
                onPressed: onSearchSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.ink,
                  foregroundColor: palette.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Search'),
              );

              final clearButton = OutlinedButton(
                onPressed: hasText ? onClearSearch : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.inkMuted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  side: BorderSide(
                    color: hasText ? palette.border : palette.divider,
                  ),
                ),
                child: const Text('Clear'),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchField,
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: searchButton),
                        const SizedBox(width: 8),
                        clearButton,
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: searchField),
                  const SizedBox(width: 10),
                  searchButton,
                  const SizedBox(width: 8),
                  clearButton,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final filter in ItemFilter.values)
                    _FilterChipButton(
                      filter: filter,
                      selected: selectedFilter == filter,
                      onSelected: () => onFilterSelected(filter),
                    ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasLoadedOnce)
                    Text(
                      '$resultCount ${resultCount == 1 ? 'ITEM' : 'ITEMS'}',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: isLoading ? null : onRefresh,
                    tooltip: 'Refresh list',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.filter,
    required this.selected,
    required this.onSelected,
  });

  final ItemFilter filter;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);

    final (selectedBg, selectedBorder, selectedFg) = switch (filter) {
      ItemFilter.lost => (palette.lostBg, palette.lostBorder, palette.lostFg),
      ItemFilter.found => (
        palette.foundBg,
        palette.foundBorder,
        palette.foundFg,
      ),
      ItemFilter.open => (palette.openBg, palette.openBorder, palette.openFg),
      ItemFilter.recovered => (
        palette.recoveredBg,
        palette.recoveredBorder,
        palette.recoveredFg,
      ),
      ItemFilter.all => (palette.ink, palette.ink, palette.surface),
    };

    return ChoiceChip(
      label: Text(filter.label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      backgroundColor: palette.surfaceSubtle.withValues(alpha: 0.6),
      selectedColor: selectedBg,
      side: BorderSide(color: selected ? selectedBorder : palette.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: TextStyle(
        color: selected ? selectedFg : palette.inkMuted,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 13,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.lostBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.lostBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 520;
          final errorText = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: palette.lostFg,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.lostFg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          );

          final retryButton = OutlinedButton.icon(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.lostFg,
              side: BorderSide(color: palette.lostBorder),
              backgroundColor: palette.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Retry'),
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                errorText,
                const SizedBox(height: 10),
                retryButton,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: errorText),
              const SizedBox(width: 12),
              retryButton,
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasFilters,
    required this.onClearFilters,
    required this.onReportLost,
    required this.onReportFound,
  });

  final bool hasFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onReportLost;
  final VoidCallback onReportFound;

  @override
  Widget build(BuildContext context) {
    final palette = FindItColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 52, horizontal: 24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: palette.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              hasFilters
                  ? Icons.filter_alt_off_outlined
                  : Icons.inventory_outlined,
              size: 28,
              color: palette.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No matching reports found' : 'No campus reports yet',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontSize: 21),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              hasFilters
                  ? 'Try adjusting your search keywords or switching back to All reports.'
                  : 'Lost something on campus or turned in a found item? Post the first report to get started.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 18),
          if (hasFilters)
            OutlinedButton.icon(
              onPressed: onClearFilters,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.ink,
                side: BorderSide(color: palette.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              icon: const Icon(Icons.clear_all_rounded, size: 18),
              label: const Text('Clear Filters'),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onReportLost,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.lostAccent,
                    foregroundColor: palette.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  icon: const Icon(Icons.search_off_rounded, size: 18),
                  label: const Text('Report Lost Item'),
                ),
                FilledButton.icon(
                  onPressed: onReportFound,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.foundAccent,
                    foregroundColor: palette.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  icon: const Icon(Icons.inventory_2_outlined, size: 18),
                  label: const Text('Report Found Item'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
