import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../core/widgets/valto_mascot.dart';
import '../../core/widgets/vault_back_button.dart';
import '../../models/location_data.dart';
import '../../services/notification_service.dart';

class WarrantyLbsScreen extends StatefulWidget {
  final bool showBack;

  const WarrantyLbsScreen({super.key, this.showBack = false});

  @override
  State<WarrantyLbsScreen> createState() => _WarrantyLbsScreenState();
}

class _WarrantyLbsScreenState extends State<WarrantyLbsScreen> {
  static const LatLng _jogjaCenter = LatLng(-7.774, 110.391);

  final MapController _mapController = MapController();
  Position? _userPosition;
  bool _isLoading = false;
  String _selectedBrand = 'All';
  LocationData? _selectedCenter;

  // cek status gps dan izin lokasi lalu ambil koordinat user saat ini
  Future<void> _locateUser() async {
    HapticFeedback.lightImpact();
    setState(() => _isLoading = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          VaultToast.show(
            context,
            icon: Icons.location_off_outlined,
            iconColor: Color(0xFFDC2626),
            message: 'GPS tidak aktif.',
          );
        }
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            VaultToast.show(
              context,
              icon: Icons.location_off_outlined,
              iconColor: Color(0xFFDC2626),
              message: 'Permission lokasi ditolak.',
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          VaultToast.show(
            context,
            icon: Icons.location_off_outlined,
            iconColor: Color(0xFFDC2626),
            message: 'Permission lokasi diblokir.',
          );
        }
        return;
      }

      // coba posisi terkini dengan timeout, fallback ke lokasi terakhir jika emulator lambat
      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
      }

      if (!mounted) return;
      if (pos == null) {
        VaultToast.show(
          context,
          icon: Icons.location_off_outlined,
          iconColor: Color(0xFFDC2626),
          message: 'Gagal mendapatkan koordinat GPS.',
        );
        return;
      }
      setState(() => _userPosition = pos);
      _mapController.move(LatLng(pos.latitude, pos.longitude), 13.5);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // kembalikan datetime baru (null jika user tekan cancel) agar tidak pakai jadwal lama
  Future<DateTime?> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 1))),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // validasi waktu harus di masa depan lalu jadwalkan notifikasi pengingat ke target lokasi
  Future<void> _handleScheduleReminder(LocationData target) async {
    final picked = await _pickDateTime();
    if (picked == null || !mounted) return;

    if (!picked.isAfter(DateTime.now())) {
      VaultToast.show(
        context,
        icon: Icons.error_outline_rounded,
        iconColor: Color(0xFFDC2626),
        message: 'Pilih waktu di masa depan.',
      );
      return;
    }

    try {
      await NotificationService().scheduleNotification(
        id: 1,
        title: 'Klaim Garansi: ${target.name}',
        body: 'Waktunya kunjungi ${target.name}',
        scheduledTime: picked,
      );
      if (!mounted) return;
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      VaultToast.show(
        context,
        icon: Icons.alarm_on_outlined,
        message: 'Reminder ${target.name} diset jam $hh:$mm',
      );
    } catch (_) {
      if (mounted) {
        VaultToast.show(
          context,
          icon: Icons.error_outline_rounded,
          iconColor: Color(0xFFDC2626),
          message: 'Gagal menjadwalkan reminder.',
        );
      }
    }
  }

  void _selectCenter(LocationData loc) {
    HapticFeedback.selectionClick();
    final isSame = _selectedCenter?.name == loc.name;
    setState(() => _selectedCenter = isSame ? null : loc);
    if (!isSame) _mapController.move(LatLng(loc.lat, loc.lng), 14.5);
  }

  @override
  Widget build(BuildContext context) {
    final brands = ['All', 'Asus', 'Apple', 'Samsung', 'Xiaomi', 'Lenovo', 'Sony'];
    // hitung jarak dari koordinat user ke tiap service center lalu urutkan dari yang terdekat
    final filtered = dummyLocations
        .where((loc) => _selectedBrand == 'All' || loc.brand == _selectedBrand)
        .map((loc) {
      final dist = _userPosition == null
          ? null
          : Geolocator.distanceBetween(
              _userPosition!.latitude,
              _userPosition!.longitude,
              loc.lat,
              loc.lng,
            );
      return {'loc': loc, 'dist': dist};
    }).toList();

    if (_userPosition != null) {
      filtered.sort(
        (a, b) => ((a['dist'] as double?) ?? 0).compareTo((b['dist'] as double?) ?? 0),
      );
    }

    final nearCount = filtered
        .where((e) => e['dist'] != null && (e['dist'] as double) < 2000)
        .length;
    final defaultTarget = filtered.isNotEmpty
        ? filtered.first['loc'] as LocationData
        : dummyLocations.first;
    final reminderTarget = _selectedCenter ?? defaultTarget;

    return Scaffold(
      backgroundColor: Color(0xFFFAF9F6),
      appBar: widget.showBack
          ? AppBar(
              backgroundColor: Color(0xFFFAF9F6),
              elevation: 0,
              leading: const VaultBackButton(),
              title: Text('LBS Care Centers', style: VaultTypography.sectionTitle),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            // header ringkas di 25% atas layar (status ramah untuk user)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  // warna card header radar
                  color: Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Color(0xFFEBE8E0)),
                ),
                child: Row(
                  children: [
                    const ValtoMascot(size: 44, mood: ValtoMood.detective),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'OFFICIAL SERVICE RADAR',
                            style: VaultTypography.mono(
                              fontSize: 10,
                              letterSpacing: 1.2,
                              color: Color(0xFFD97706),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _userPosition == null
                                ? 'Tekan GPS Terdekat untuk urutkan lokasi'
                                : 'Lokasi aktif · $nearCount tempat dekatmu (< 2 km)',
                            style: VaultTypography.sans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // peta mini openstreetmap untuk lihat posisi dan tap pin service center
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 180,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _jogjaCenter,
                      initialZoom: 12.8,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.vaulted.vaulted',
                      ),
                      MarkerLayer(
                        markers: [
                          ...filtered.map((item) {
                            final loc = item['loc'] as LocationData;
                            final dist = item['dist'] as double?;
                            final isNear = dist != null && dist < 2000;
                            final isSelected = _selectedCenter?.name == loc.name;
                            return Marker(
                              point: LatLng(loc.lat, loc.lng),
                              width: 36,
                              height: 36,
                              child: GestureDetector(
                                onTap: () => _selectCenter(loc),
                                child: Icon(
                                  Icons.location_on_rounded,
                                  size: isSelected ? 34 : 28,
                                  color: isSelected
                                      ? Color(0xFF141413)
                                      : (isNear ? Color(0xFF16A34A) : Color(0xFFD97706)),
                                ),
                              ),
                            );
                          }),
                          if (_userPosition != null)
                            Marker(
                              point: LatLng(_userPosition!.latitude, _userPosition!.longitude),
                              width: 28,
                              height: 28,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2.5),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // daftar service center terdekat
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final loc = filtered[index]['loc'] as LocationData;
                  final dist = filtered[index]['dist'] as double?;
                  final isNear = dist != null && dist < 2000;
                  final isSelected = _selectedCenter?.name == loc.name;
                  return GestureDetector(
                    onTap: () => _selectCenter(loc),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        // warna card daftar service center
                        color: isNear ? Color(0xFFDCFCE7) : Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? Color(0xFF141413)
                              : (isNear ? Color(0xFF16A34A) : Color(0xFFEBE8E0)),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Color(0xFFF4F3EE),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.build_circle_outlined,
                              color: isSelected
                                  ? Color(0xFF141413)
                                  : (isNear ? Color(0xFF16A34A) : Color(0xFFC0A85C)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(loc.name, style: VaultTypography.cardLabel),
                                Text(loc.address, style: VaultTypography.cardSub),
                              ],
                            ),
                          ),
                          if (dist != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  dist < 1000
                                      ? '${dist.toStringAsFixed(0)} m'
                                      : '${(dist / 1000).toStringAsFixed(1)} km',
                                  style: VaultTypography.mono(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isNear ? Color(0xFF16A34A) : Color(0xFF141413),
                                  ),
                                ),
                                if (isNear)
                                  Text(
                                    'Dekat Kamu',
                                    style: VaultTypography.sans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF16A34A),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // area kontrol bawah (thumb zone): filter brand, tes notif, gps & reminder
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFFFFFFF),
                border: Border(top: BorderSide(color: Color(0xFFEBE8E0))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...brands.map((b) {
                          final sel = _selectedBrand == b;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedBrand = b);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: sel ? Color(0xFF141413) : Color(0xFFF4F3EE),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                b,
                                style: VaultTypography.sans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: sel ? Colors.white : Color(0xFF73716A),
                                ),
                              ),
                            ),
                          );
                        }),
                        GestureDetector(
                          onTap: () async {
                            await NotificationService().showInstantNotification(
                              title: 'VAULTED Warranty Sentinel',
                              body: 'Service center resmi siap untuk klaim garansi.',
                            );
                            if (context.mounted) {
                              VaultToast.show(context, message: 'Notifikasi garansi dikirim!');
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              'Tes Notif',
                              style: VaultTypography.sans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tujuan reminder: ${reminderTarget.name} (tap peta/kartu)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VaultTypography.cardSub,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _locateUser,
                          icon: const Icon(Icons.my_location, size: 16),
                          label: Text(_isLoading ? 'Locating...' : 'GPS Terdekat'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFC0A85C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _handleScheduleReminder(reminderTarget),
                          icon: const Icon(Icons.alarm, size: 16),
                          label: const Text('Set Reminder'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF141413),
                            foregroundColor: Color(0xFFFFFFFF),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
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
