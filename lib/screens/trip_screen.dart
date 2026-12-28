import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/itinerary.dart';
import '../models/accommodation.dart';
import '../services/trip_service.dart';
import '../services/itinerary_service.dart';
import '../services/accommodation_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';

class TripScreen extends StatefulWidget {
  const TripScreen({super.key});
  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  final service = TripService();
  late Future<List<Trip>> futureTrips;

  @override
  void initState() {
    super.initState();
    futureTrips = service.getTrips();
  }

  void reload() {
    if (!mounted) return;
    setState(() {
      futureTrips = service.getTrips();
    });
  }

  Future<void> deleteTrip(Trip trip) async {
    final yes = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Hapus trip?'),
      content: Text('Trip "${trip.title}" akan dihapus.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
      ],
    ));
    if (yes == true && trip.id != null) {
      try {
        await service.deleteTrip(trip.id!);
        reload();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip berhasil dihapus')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      }
    }
  }

  Future<void> openForm([Trip? trip]) async {
    final title = TextEditingController(text: trip?.title ?? '');
    final status = TextEditingController(text: trip?.status ?? 'planned');
    DateTime? start = trip?.startDate;
    DateTime? end = trip?.endDate;
    final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) => AlertDialog(
      title: Text(trip == null ? 'Tambah Trip' : 'Edit Trip'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Judul trip')),
        TextField(controller: status, decoration: const InputDecoration(labelText: 'Status')),
        TextButton(onPressed: () async {
          final d = await showDatePicker(context: ctx, initialDate: start ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (d != null) setLocal(() => start = d);
        }, child: Text('Tanggal mulai: ${start?.toString().split(' ').first ?? 'Pilih'}')),
        TextButton(onPressed: () async {
          final d = await showDatePicker(context: ctx, initialDate: end ?? start ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (d != null) setLocal(() => end = d);
        }, child: Text('Tanggal selesai: ${end?.toString().split(' ').first ?? 'Pilih'}')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
      ],
    )));
    if (saved == true && title.text.trim().isNotEmpty) {
      try {
        final item = Trip(id: trip?.id, title: title.text.trim(), startDate: start, endDate: end, status: status.text.trim());
        if (trip == null) await service.createTrip(item); else await service.updateTrip(item);
        reload();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip tersimpan')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah trip'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              width: double.infinity,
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
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.luggage_rounded,
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Rencanakan trip',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.surface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Susun itinerary dan kelola akomodasi perjalananmu bersama Trive.',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.surface.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Trip>>(
              future: futureTrips,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const AppLoadingView(message: 'Memuat daftar trip...');
                }
                if (snapshot.hasError) {
                  return AppErrorView(
                    message: 'Gagal memuat trip\n${snapshot.error}',
                    onRetry: reload,
                  );
                }
                final trips = snapshot.data ?? [];
                if (trips.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: AppEmptyView(
                        icon: Icons.luggage_outlined,
                        title: 'Belum ada trip',
                        message:
                            'Tekan tombol Tambah trip untuk mulai merencanakan perjalanan pertamamu.',
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: trips.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final trip = trips[i];
                    final String startStr =
                        trip.startDate?.toString().split(' ').first ?? '-';
                    final String endStr =
                        trip.endDate?.toString().split(' ').first ?? '-';
                    final (String statusLabel, Color statusBg, Color statusFg) =
                        _statusStyle(trip.status);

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
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TripDetailScreen(trip: trip),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.flight_takeoff_rounded,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusBg,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: statusFg,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      trip.title,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: <Widget>[
                                        const Icon(
                                          Icons.date_range_outlined,
                                          size: 14,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            '$startStr s/d $endStr',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'edit') openForm(trip);
                                  if (v == 'delete') deleteTrip(trip);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Hapus'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  (String, Color, Color) _statusStyle(String rawStatus) {
    switch (rawStatus.trim().toLowerCase()) {
      case 'ongoing':
      case 'berlangsung':
        return ('Berlangsung', AppColors.successSoft, AppColors.success);
      case 'completed':
      case 'done':
      case 'selesai':
        return ('Selesai', AppColors.surfaceMuted, AppColors.textSecondary);
      default:
        return ('Terencana', AppColors.primarySoft, AppColors.primaryDark);
    }
  }
}

class TripDetailScreen extends StatelessWidget {
  final Trip trip;
  const TripDetailScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) => DefaultTabController(length: 2, child: Scaffold(
    appBar: AppBar(title: Text(trip.title), bottom: const TabBar(tabs: [Tab(text: 'Itinerary'), Tab(text: 'Accommodation')])),
    body: TabBarView(children: [
      _ItineraryTab(tripId: trip.id ?? 0),
      _AccommodationTab(tripId: trip.id ?? 0),
    ]),
  ));
}

class _ItineraryTab extends StatefulWidget {
  final int tripId;
  const _ItineraryTab({required this.tripId});
  @override
  State<_ItineraryTab> createState() => _ItineraryTabState();
}

class _ItineraryTabState extends State<_ItineraryTab> {
  final service = ItineraryService();
  late Future<List<Itinerary>> future;
  @override
  void initState() { super.initState(); future = service.getByTrip(widget.tripId); }
  void reload() {
    if (!mounted) return;
    setState(() {
      future = service.getByTrip(widget.tripId);
    });
  }

  Future<void> form([Itinerary? old]) async {
    final time = TextEditingController(text: old?.time ?? '');
    final activity = TextEditingController(text: old?.activityName ?? '');
    final location = TextEditingController(text: old?.location ?? '');
    final ok = await _simpleForm(context, old == null ? 'Tambah itinerary' : 'Edit itinerary', [
      ('Waktu', time), ('Aktivitas', activity), ('Lokasi', location)
    ]);
    if (ok) {
      try {
        final item = Itinerary(id: old?.id, tripId: widget.tripId, time: time.text, activityName: activity.text, location: location.text);
        if (old == null) await service.create(item); else await service.update(item);
        reload();
      } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Itinerary>>(future: future, builder: (c, s) {
    if (s.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
    if (s.hasError) return Center(child: Text('Error: ${s.error}'));
    final list = s.data ?? [];
    return Column(children: [
      Expanded(child: list.isEmpty ? const Center(child: Text('Belum ada itinerary')) : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (c, i) {
          final x = list[i];
          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  x.time.isEmpty ? '--:--' : x.time,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              title: Text(x.activityName, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(x.location),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: () async {
                  if (x.id == null) return;
                  final yes = await _confirm(context);
                  if (yes) { try { await service.delete(x.id!); reload(); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); } }
                },
              ),
              onTap: () => form(x),
            ),
          );
        },
      )),
      Padding(padding: const EdgeInsets.all(16), child: FilledButton.icon(onPressed: () => form(), icon: const Icon(Icons.add_rounded), label: const Text('Tambah itinerary'))),
    ]);
  });
}

class _AccommodationTab extends StatefulWidget {
  final int tripId;
  const _AccommodationTab({required this.tripId});
  @override
  State<_AccommodationTab> createState() => _AccommodationTabState();
}

class _AccommodationTabState extends State<_AccommodationTab> {
  final service = AccommodationService();
  late Future<List<Accommodation>> future;
  @override
  void initState() { super.initState(); future = service.getByTrip(widget.tripId); }
  void reload() {
    if (!mounted) return;
    setState(() {
      future = service.getByTrip(widget.tripId);
    });
  }

  Future<void> form([Accommodation? old]) async {
    final name = TextEditingController(text: old?.name ?? '');
    final address = TextEditingController(text: old?.address ?? '');
    final price = TextEditingController(text: old?.pricePerNight.toString() ?? '0');
    final notes = TextEditingController(text: old?.notes ?? '');
    final ok = await _simpleForm(context, old == null ? 'Tambah accommodation' : 'Edit accommodation', [
      ('Nama', name), ('Alamat', address), ('Harga per malam', price), ('Catatan', notes)
    ]);
    if (ok) {
      try {
        final item = Accommodation(id: old?.id, name: name.text, address: address.text, pricePerNight: num.tryParse(price.text) ?? 0, notes: notes.text);
        if (old == null) await service.create(widget.tripId, item); else await service.update(item);
        reload();
      } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Accommodation>>(future: future, builder: (c, s) {
    if (s.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
    if (s.hasError) return Center(child: Text('Error: ${s.error}'));
    final list = s.data ?? [];
    return Column(children: [
      Expanded(child: list.isEmpty ? const Center(child: Text('Belum ada accommodation')) : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (c, i) {
          final x = list[i];
          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.hotel_rounded, color: AppColors.primaryDark),
              ),
              title: Text(x.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${x.address}\n${formatRupiah(x.pricePerNight)} / malam${x.notes.isNotEmpty ? '\n${x.notes}' : ''}'),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: () async {
                  if (x.id == null) return;
                  final yes = await _confirm(context);
                  if (yes) { try { await service.delete(x.id!); reload(); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); } }
                },
              ),
              onTap: () => form(x),
            ),
          );
        },
      )),
      Padding(padding: const EdgeInsets.all(16), child: FilledButton.icon(onPressed: () => form(), icon: const Icon(Icons.add_rounded), label: const Text('Tambah accommodation'))),
    ]);
  });
}

Future<bool> _simpleForm(BuildContext context, String title, List<(String, TextEditingController)> fields) async {
  final result = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
    title: Text(title),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: fields.map((f) => TextField(
      controller: f.$2, decoration: InputDecoration(labelText: f.$1),
    )).toList())),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
    ],
  ));
  return result == true;
}

Future<bool> _confirm(BuildContext context) async => await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
  title: const Text('Konfirmasi hapus'),
  content: const Text('Yakin ingin menghapus data ini?'),
  actions: [
    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
  ],
)) == true;
