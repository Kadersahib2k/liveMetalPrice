import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/custom_error_widget.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../../../providers/providers.dart';
import '../../home/widgets/price_tile.dart';

/// Screen allowing instant search and filter mechanisms over supported metals.
class SearchScreen extends ConsumerStatefulWidget {
  /// Constructor
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Watch current pricing data
    final pricesAsync = ref.watch(metalPricesProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search metal by name or symbol...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () => _searchController.clear(),
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
            style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16),
          ),
        ),
      ),
      body: pricesAsync.when(
        loading: () => SkeletonLoading.metalListSkeleton(context),
        error: (error, _) => CustomErrorWidget(
          title: 'Search Unavailable',
          message: error.toString(),
          error: error,
        ),
        data: (metalPrices) {
          // Perform filtering based on query match against name or symbol
          final results = metalPrices.where((metal) {
            final query = _searchQuery.toLowerCase();
            return metal.name.toLowerCase().contains(query) ||
                metal.symbol.toLowerCase().contains(query);
          }).toList();

          if (results.isEmpty) {
            return EmptyWidget(
              title: 'No Matches Found',
              message: 'We couldn\'t find any metals matching "$_searchQuery".',
              icon: Icons.search_off_rounded,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return PriceTile(metal: results[index]);
            },
          );
        },
      ),
    );
  }
}
