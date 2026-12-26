import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/itinerary.dart';
import '../models/accommodation.dart';
import '../services/trip_service.dart';
import '../services/itinerary_service.dart';
import '../services/accommodation_service.dart';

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

  void reload() => setState(() => futureTrips = service.getTrips());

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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My Trips')),
    floatingActionButton: FloatingActionButton(onPressed: () => openForm(), child: const Icon(Icons.add)),
    body: FutureBuilder<List<Trip>>(
      future: futureTrips,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Gagal memuat trip\\n${snapshot.error}', textAlign: TextAlign.center));
        final trips = snapshot.data ?? [];
        if (trips.isEmpty) return const Center(child: Text('Belum ada trip. Tekan + untuk menambahkan.'));
        return ListView.builder(itemCount: trips.length, itemBuilder: (context, i) {
          final trip = trips[i];
          return Card(child: ListTile(
            title: Text(trip.title),
            subtitle: Text('${trip.status} • ${trip.startDate?.toString().split(' ').first ?? '-'} sampai ${trip.endDate?.toString().split(' ').first ?? '-'}'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TripDetailScreen(trip: trip))),
            trailing: PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') openForm(trip); if (v == 'delete') deleteTrip(trip); },
              itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Hapus'))]),
          ));
        });
      },
    ),
  );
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
  void reload() => setState(() => future = service.getByTrip(widget.tripId));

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
      Expanded(child: list.isEmpty ? const Center(child: Text('Belum ada itinerary')) : ListView(children: list.map((x) => ListTile(
        title: Text(x.activityName), subtitle: Text('${x.time} • ${x.location}'),
        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () async {
          if (x.id == null) return;
          final yes = await _confirm(context);
          if (yes) { try { await service.delete(x.id!); reload(); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); } }
        }),
        onTap: () => form(x),
      )).toList())),
      Padding(padding: const EdgeInsets.all(8), child: FilledButton.icon(onPressed: () => form(), icon: const Icon(Icons.add), label: const Text('Tambah itinerary'))),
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
  void reload() => setState(() => future = service.getByTrip(widget.tripId));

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
      Expanded(child: list.isEmpty ? const Center(child: Text('Belum ada accommodation')) : ListView(children: list.map((x) => ListTile(
        title: Text(x.name), subtitle: Text('${x.address}\\n${x.pricePerNight} / malam\\n${x.notes}'),
        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () async {
          if (x.id == null) return;
          final yes = await _confirm(context);
          if (yes) { try { await service.delete(x.id!); reload(); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); } }
        }),
        onTap: () => form(x),
      )).toList())),
      Padding(padding: const EdgeInsets.all(8), child: FilledButton.icon(onPressed: () => form(), icon: const Icon(Icons.add), label: const Text('Tambah accommodation'))),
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
