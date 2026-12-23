import 'package:flutter/material.dart';

import '../models/glow_models.dart';
import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import '../utils/format.dart';
import 'recommendation_page.dart';

/// Booking jadwal konsultasi dengan dokter + daftar janji.
class BookingPage extends StatefulWidget {
  final UserModel user;

  const BookingPage({super.key, required this.user});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  final _formKey = GlobalKey<FormState>();
  final _complaintC = TextEditingController();

  Doctor? _doctor;
  String _mode = SkinData.consultModes.first;
  DateTime? _date;
  String? _slot;
  List<Booking> _bookings = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _tab.dispose();
    _complaintC.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final list = await StorageService.getBookings(widget.user.username);
    if (!mounted) return;
    setState(() => _bookings = list);
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool _isPast(String slot) {
    final date = _date;
    if (date == null) return false;
    final parts = slot.split(':');
    final dt = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
    return dt.isBefore(DateTime.now());
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? _today,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _slot = null;
    });
  }

  Future<void> _submit() async {
    final doctor = _doctor;
    final date = _date;
    final slot = _slot;

    if (doctor == null) {
      showGlowSnack(context, 'Pilih dokter terlebih dahulu', error: true);
      return;
    }
    if (date == null) {
      showGlowSnack(context, 'Pilih tanggal konsultasi', error: true);
      return;
    }
    if (slot == null) {
      showGlowSnack(context, 'Pilih jam konsultasi', error: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final clash = _bookings.any(
      (b) => b.doctor == doctor.name && isSameDay(b.date, date) && b.time == slot,
    );
    if (clash) {
      showGlowSnack(
        context,
        'Kamu sudah punya janji dengan dokter ini di jam tersebut',
        error: true,
      );
      return;
    }

    setState(() => _saving = true);
    final booking = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      doctor: doctor.name,
      specialty: doctor.specialty,
      date: date,
      time: slot,
      mode: _mode,
      complaint: _complaintC.text.trim(),
      fee: doctor.fee,
    );
    await StorageService.addBooking(widget.user.username, booking);
    await _reload();
    if (!mounted) return;

    setState(() {
      _saving = false;
      _doctor = null;
      _date = null;
      _slot = null;
      _mode = SkinData.consultModes.first;
      _complaintC.clear();
    });
    showGlowSnack(context, 'Janji konsultasi berhasil dibuat');
    _tab.animateTo(1);
  }

  Future<void> _cancel(Booking booking) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GlowColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Batalkan janji?'),
        content: Text(
          'Janji dengan ${booking.doctor} pada ${formatDate(booking.date)} pukul ${booking.time} akan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.removeBooking(widget.user.username, booking.id);
    await _reload();
    if (!mounted) return;
    showGlowSnack(context, 'Janji dibatalkan');
  }

  Widget _doctorCard(Doctor d) {
    final selected = _doctor?.name == d.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => setState(() => _doctor = d),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? GlowColors.roseSoft : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? GlowColors.roseDeep : GlowColors.yellow,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: GlowColors.mint,
                child: Icon(Icons.medical_services_outlined,
                    color: GlowColors.plum),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      d.specialty,
                      style: const TextStyle(
                        color: GlowColors.plumLight,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        Text(' ${d.rating}  ·  ${d.experience}',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                formatRupiah(d.fee),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('1. Pilih Dokter', icon: Icons.person_search),
            const SizedBox(height: 12),
            for (final d in SkinData.doctors) _doctorCard(d),
            const SizedBox(height: 8),
            const SectionTitle('2. Mode Konsultasi', icon: Icons.chat_outlined),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final m in SkinData.consultModes)
                  ChoiceChip(
                    label: Text(m),
                    selected: _mode == m,
                    selectedColor: GlowColors.rose,
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionTitle('3. Tanggal & Jam', icon: Icons.event),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: GlowColors.plum,
                  side: const BorderSide(color: GlowColors.roseDeep),
                  shape: const StadiumBorder(),
                ),
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _date == null ? 'Pilih tanggal' : formatDateLong(_date!),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_date == null)
              const Text(
                'Pilih tanggal untuk melihat jam yang tersedia.',
                style: TextStyle(color: GlowColors.plumLight, fontSize: 13),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in SkinData.timeSlots)
                    ChoiceChip(
                      label: Text(s),
                      selected: _slot == s,
                      selectedColor: GlowColors.rose,
                      onSelected:
                          _isPast(s) ? null : (_) => setState(() => _slot = s),
                    ),
                ],
              ),
            const SizedBox(height: 20),
            const SectionTitle('4. Keluhan', icon: Icons.edit_note),
            const SizedBox(height: 10),
            TextFormField(
              controller: _complaintC,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Ceritakan keluhan kulitmu secara singkat',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Keluhan tidak boleh kosong';
                }
                if (v.trim().length < 5) {
                  return 'Jelaskan keluhan minimal 5 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            if (_doctor != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Estimasi biaya: ${formatRupiah(_doctor!.fee)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _submit,
                icon: const Icon(Icons.check),
                label: const Text('Buat Janji'),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Data dokter dan jadwal pada aplikasi ini adalah contoh untuk keperluan tugas.',
              style: TextStyle(
                fontSize: 11,
                color: GlowColors.plumLight,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingsTab() {
    if (_bookings.isEmpty) {
      return EmptyState(
        icon: Icons.event_busy_outlined,
        title: 'Belum ada janji',
        message: 'Buat janji konsultasi pertamamu di tab Buat Janji.',
        action: ElevatedButton(
          onPressed: () => _tab.animateTo(0),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Buat Janji'),
          ),
        ),
      );
    }

    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final b in _bookings)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          b.doctor,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      TagPill(
                        b.dateTime.isBefore(now) ? 'Selesai' : 'Terjadwal',
                        color: b.dateTime.isBefore(now)
                            ? GlowColors.lavender
                            : GlowColors.mint,
                      ),
                    ],
                  ),
                  Text(
                    b.specialty,
                    style: const TextStyle(
                      color: GlowColors.plumLight,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.event, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text('${formatDateLong(b.date)}, ${b.time}'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.videocam_outlined, size: 18),
                      const SizedBox(width: 6),
                      Text('${b.mode}  ·  ${formatRupiah(b.fee)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Keluhan: ${b.complaint}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: b.dateTime.isBefore(now)
                        ? TextButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecommendationPage(user: widget.user),
                              ),
                            ),
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Lihat rekomendasi skincare'),
                          )
                        : TextButton.icon(
                            onPressed: () => _cancel(b),
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: const Text('Batalkan'),
                          ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Dokter'),
        bottom: TabBar(
          controller: _tab,
          labelColor: GlowColors.plum,
          indicatorColor: GlowColors.roseDeep,
          tabs: [
            const Tab(text: 'Buat Janji'),
            Tab(text: 'Janji Saya (${_bookings.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_createTab(), _bookingsTab()],
      ),
    );
  }
}
