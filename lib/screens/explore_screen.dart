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
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDestinations(showLoader: false);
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

    return RefreshIndicator(
      onRefresh: () => _loadDestinations(showLoader: false),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double textScale = MediaQuery.textScalerOf(context).scale(1);
          final double extraHeight =
              44.0 * (textScale - 1.0).clamp(0.0, 2.5).toDouble();

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: _destinations.length,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 240 + extraHeight,
            ),
            itemBuilder: (BuildContext context, int index) {
              final Destination destination = _destinations[index];
              return _DestinationCard(
                destination: destination,
                onTap: () => _openDestination(destination),
              );
            },
          );
        },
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

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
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
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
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
                  const SizedBox(height: 7),
                  Text(
                    formatRupiah(destination.ticketPrice),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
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
    const Widget fallback = ColoredBox(
      color: AppColors.primarySoft,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 36,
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
