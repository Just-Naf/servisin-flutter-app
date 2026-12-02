import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../core/theme.dart';

class LocationPickerPage extends StatefulWidget {
  final GeoPoint initialPoint;
  final String initialAddress;
  const LocationPickerPage({super.key, required this.initialPoint, required this.initialAddress});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final _mapCtrl = MapController();
  late LatLng _selected;
  late TextEditingController _alamatCtrl;
  bool _loadingGeo = false;

  @override
  void initState() {
    super.initState();
    _selected = LatLng(widget.initialPoint.latitude, widget.initialPoint.longitude);
    _alamatCtrl = TextEditingController(text: widget.initialAddress);
  }

  Future<void> _fetchAddress(LatLng pos) async {
    setState(() => _loadingGeo = true);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${pos.latitude}&lon=${pos.longitude}&accept-language=id',
      );
      final resp = await http.get(uri, headers: {'User-Agent': 'ServisInCapstoneApp/1.0'});
      if (resp.statusCode == 200 && mounted) {
        final data = jsonDecode(resp.body);
        if (data['display_name'] != null) setState(() => _alamatCtrl.text = data['display_name']);
      }
    } catch (_) {} finally {
      if (mounted) setState(() => _loadingGeo = false);
    }
  }

  Future<void> _gunakanGps() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
    final pos = await Geolocator.getCurrentPosition();
    final baru = LatLng(pos.latitude, pos.longitude);
    setState(() => _selected = baru);
    _mapCtrl.move(baru, 16);
    await _fetchAddress(baru);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih lokasi layanan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapCtrl,
                      options: MapOptions(
                        initialCenter: _selected,
                        initialZoom: 15,
                        onTap: (_, p) {
                          setState(() => _selected = p);
                          _fetchAddress(p);
                        },
                      ),
                      children: [
                        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'id.ac.utdi.servisin'),
                        MarkerLayer(markers: [
                          Marker(point: _selected, width: 48, height: 48, child: const Icon(Icons.location_pin, color: AppColors.primary, size: 46)),
                        ]),
                      ],
                    ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        color: Colors.white.withOpacity(0.85),
                        child: const Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(controller: _alamatCtrl, decoration: InputDecoration(labelText: _loadingGeo ? 'Mengambil alamat...' : 'Alamat & patokan')),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
              onPressed: _gunakanGps,
              icon: const Icon(Icons.my_location, color: AppColors.primary),
              label: const Text('Gunakan lokasi saya', style: TextStyle(color: AppColors.primary)),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, {'geopoint': GeoPoint(_selected.latitude, _selected.longitude), 'alamat': _alamatCtrl.text}),
              child: const Text('Simpan titik lokasi'),
            ),
          ],
        ),
      ),
    );
  }
}