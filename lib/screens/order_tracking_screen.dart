import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/batch_passport.dart';
import '../services/batch_passport_service.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderCode,
    required this.service,
    this.initialDelivery,
  });

  final String orderCode;
  final BatchPassportService service;
  final DeliveryTracking? initialDelivery;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final MapController _mapController = MapController();
  Timer? _pollTimer;
  DeliveryTracking? _delivery;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _delivery = widget.initialDelivery;
    _fetchLatest();
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) => _fetchLatest());
  }

  Future<void> _fetchLatest() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final passport = await widget.service.fetchBatch(widget.orderCode);
      if (!mounted) return;
      setState(() => _delivery = passport.delivery);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = _delivery;
    final origin = LatLng(d?.origin.lat ?? 21.2514, d?.origin.lng ?? 81.6296);
    final rider = LatLng(d?.rider.lat ?? 21.2410, d?.rider.lng ?? 81.6180);
    final dest = LatLng(d?.dest.lat ?? 21.2330, d?.dest.lng ?? 81.6050);
    final stage = d?.stage ?? 'PACKED';
    final eta = d?.etaMinutes ?? 0;

    final steps = ['Packed', 'In Transit', 'Nearby', 'Delivered'];
    final activeStep = switch (stage.toUpperCase()) {
      'DELIVERED' => 3,
      'NEARBY' => 2,
      'OUT_FOR_DELIVERY' || 'IN_TRANSIT' => 1,
      _ => 0,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('Track ${widget.orderCode}'),
        actions: [
          IconButton(
            onPressed: _fetchLatest,
            icon: _refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(initialCenter: rider, initialZoom: 13),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.savirm.desiroots',
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [origin, rider, dest],
                          strokeWidth: 4,
                          color: Colors.deepOrange,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: origin,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.storefront, color: Colors.brown),
                        ),
                        Marker(
                          point: rider,
                          width: 46,
                          height: 46,
                          child: const CircleAvatar(
                            backgroundColor: Colors.deepOrange,
                            child: Icon(Icons.delivery_dining, color: Colors.white),
                          ),
                        ),
                        Marker(
                          point: dest,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_on, color: Colors.green, size: 36),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: FloatingActionButton.small(
                    onPressed: () => _mapController.move(rider, 13.5),
                    child: const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(stage.replaceAll('_', ' ')),
                        backgroundColor: Colors.orange.shade50,
                      ),
                      Text(
                        eta > 0 ? 'ETA $eta min' : 'Arrived',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: List.generate(steps.length, (i) {
                      final done = i <= activeStep;
                      return Expanded(
                        child: Column(
                          children: [
                            Icon(
                              done ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: done ? Colors.deepOrange : Colors.grey,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              steps[i],
                              style: const TextStyle(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

