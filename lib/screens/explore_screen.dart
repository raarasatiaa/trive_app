import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../services/destination_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'category_list_screen.dart';
import 'city_list_screen.dart';
import 'destination_detail_screen.dart';
import 'destination_form_screen.dart';

/// Tab Explore: katalog destinasi dan pintu masuk pengelolaan kategori/kota.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<Destination> _destinations = <Destination>[];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDestinations(showLoader: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDestinations({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final List<Destination> destinations =
          await DestinationService.getDestinations();
      if (!mounted) {
        return;
      }
      setState(() {
        _destinations = destinations;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      final String message = errorMessageFrom(
        error,
        'Gagal memuat daftar destinasi. Silakan coba lagi.',
      );
      if (!showLoader && _destinations.isNotEmpty) {
        setState(() {
          _isLoading = false;
        });
        showAppSnackBar(context, message, isError: true);
      } else {
        setState(() {
          _isLoading = false;
          _error = message;
        });
      }
    }
  }

  Future<void> _openCreateDestination() async {
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => const DestinationFormScreen(),
      ),
    );
    if (!mounted) {
      return;
    }
    if (created == true) {
      await _loadDestinations(showLoader: false);
    }
  }

  Future<void> _openDestination(Destination destination) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            DestinationDetailScreen(destinationId: destination.id),
      ),
    );
    if (!mounted) {
      return;
    }
    await _loadDestinations(showLoader: false);
  }

  Future<void> _openCategories() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const CategoryListScreen(),
      ),
    );
    if (!mounted) {
      return;
    }
    await _loadDestinations(showLoader: false);
  }

  Future<void> _openCities() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const CityListScreen(),
      ),
    );
    if (!mounted) {
      return;
    }
    await _loadDestinations(showLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: _openCategories,
                    icon: const Icon(Icons.category_outlined, size: 18),
                    label: const Text('Kategori'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _openCities,
                    icon: const Icon(Icons.location_city_outlined, size: 18),
                    label: const Text('Kota'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _openCreateDestination,
                child: const Row(
                  children: <Widget>[
                    Icon(Icons.add_rounded, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tambah destinasi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildContent(context)),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingView(message: 'Memuat destinasi...');
    }
    if (_error != null) {
      return AppErrorView(message: _error!, onRetry: _loadDestinations);
    }
    if (_destinations.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadDestinations(showLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: const <Widget>[
            AppEmptyView(
              icon: Icons.explore_off_outlined,
              title: 'Belum ada destinasi',
              message: 'Tambahkan destinasi pertama untuk mulai mengisi katalog Trive.',
            ),
          ],
        ),
      );
    }

    final String query = _searchQuery.trim().toLowerCase();
    final List<Destination> filteredDestinations = query.isEmpty
        ? _destinations
        : _destinations.where((Destination d) {
            return d.name.toLowerCase().contains(query) ||
                d.location.toLowerCase().contains(query) ||
                d.description.toLowerCase().contains(query);
          }).toList();

    return RefreshIndicator(
      onRefresh: () => _loadDestinations(showLoader: false),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double textScale = MediaQuery.textScalerOf(context).scale(1);
          final double extraHeight =
              44.0 * (textScale - 1.0).clamp(0.0, 2.5).toDouble();

          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: _ExploreHeroBanner(
                    totalCount: _destinations.length,
                    searchController: _searchController,
                    searchQuery: _searchQuery,
                    onSearchChanged: (String value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
              ),
              if (filteredDestinations.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, 32),
                    child: Center(
                      child: AppEmptyView(
                        icon: Icons.search_off_rounded,
                        title: 'Destinasi tidak ditemukan',
                        message:
                            'Coba kata kunci lain untuk menemukan destinasi di Trive.',
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 250,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      mainAxisExtent: 248 + extraHeight,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {
                        final Destination destination =
                            filteredDestinations[index];
                        return _DestinationCard(
                          destination: destination,
                          onTap: () => _openDestination(destination),
                        );
                      },
                      childCount: filteredDestinations.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ExploreHeroBanner extends StatelessWidget {
  const _ExploreHeroBanner({
    required this.totalCount,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  final int totalCount;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Mau liburan ke mana?',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$totalCount destinasi',
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Temukan dan pesan tiket destinasi wisata favoritmu di Trive.',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.surface.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              hintText: 'Cari destinasi atau kota...',
              hintStyle: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        searchController.clear();
                        onSearchChanged('');
                      },
                    ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primarySoft,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.onTap});

  final Destination destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String name = destination.name.trim().isEmpty
        ? 'Tanpa nama'
        : destination.name;
    final String location = destination.location.trim().isEmpty
        ? 'Lokasi belum diisi'
        : destination.location;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(child: _DestinationImage(imageUrl: destination.imageUrl)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      formatRupiah(destination.ticketPrice),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationImage extends StatelessWidget {
  const _DestinationImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    const Widget fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primarySoft, Color(0xFF99F6E4)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.landscape_rounded,
          size: 40,
          color: AppColors.primaryDark,
        ),
      ),
    );

    final String url = imageUrl.trim();
    if (url.isEmpty) {
      return fallback;
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder:
          (
            BuildContext context,
            Widget child,
            ImageChunkEvent? loadingProgress,
          ) {
            if (loadingProgress == null) {
              return child;
            }
            return const ColoredBox(
              color: AppColors.primarySoft,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),
              ),
            );
          },
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) => fallback,
    );
  }
}
