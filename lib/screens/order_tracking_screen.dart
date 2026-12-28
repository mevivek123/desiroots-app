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
  static const Color _forestGreen = Color(0xFF1B4332);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);
  static const Color _badgeBg = Color(0xFFE6F4EA);

  final MapController _mapController = MapController();
  Timer? _pollTimer;
  DeliveryTracking? _delivery;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _delivery = widget.initialDelivery;
    _fetchLatest();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => _fetchLatest(),
    );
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

  Widget _buildMapMarker({
    required IconData icon,
    required Color bgColor,
    Color iconColor = Colors.white,
    double size = 40,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor, size: size * 0.52),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _delivery;
    final origin = LatLng(
      d?.origin.lat ?? 21.2514,
      d?.origin.lng ?? 81.6296,
    );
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
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Track ${widget.orderCode}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Text(
              'Live Raipur Batch Route',
              style: TextStyle(fontSize: 11, color: Color(0xFFD8E6DF)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh location',
            onPressed: _fetchLatest,
            icon: _refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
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
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.savirm.desiroots',
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [origin, rider, dest],
                          strokeWidth: 4.5,
                          color: _forestGreen,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: origin,
                          width: 40,
                          height: 40,
                          child: _buildMapMarker(
                            icon: Icons.storefront_rounded,
                            bgColor: _textDark,
                            size: 36,
                          ),
                        ),
                        Marker(
                          point: rider,
                          width: 48,
                          height: 48,
                          child: _buildMapMarker(
                            icon: Icons.delivery_dining_rounded,
                            bgColor: _forestGreen,
                            size: 46,
                          ),
                        ),
                        Marker(
                          point: dest,
                          width: 40,
                          height: 40,
                          child: _buildMapMarker(
                            icon: Icons.location_on_rounded,
                            bgColor: const Color(0xFF2D6A4F),
                            size: 38,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: _borderColor),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sensors_rounded,
                          size: 14,
                          color: _forestGreen,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Auto-sync · 20s',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 14,
                  child: FloatingActionButton.small(
                    backgroundColor: Colors.white,
                    foregroundColor: _forestGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: _borderColor),
                    ),
                    onPressed: () => _mapController.move(rider, 13.5),
                    child: const Icon(Icons.my_location_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: const Border(top: BorderSide(color: _borderColor)),
                boxShadow: [
                  BoxShadow(
                    color: _forestGreen.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: _borderColor,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _badgeBg,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_shipping_rounded,
                                size: 15,
                                color: _forestGreen,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                stage.replaceAll('_', ' '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _surfaceBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _borderColor),
                          ),
                          child: Text(
                            stage.toUpperCase() == 'DELIVERED'
                                ? 'Delivered'
                                : (eta > 0 ? 'ETA $eta min' : 'Preparing'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(steps.length, (i) {
                        final done = i <= activeStep;
                        final isCurrent = i == activeStep;
                        return Expanded(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: i == 0
                                        ? const SizedBox.shrink()
                                        : Container(
                                            height: 2.5,
                                            color: i <= activeStep
                                                ? _forestGreen
                                                : _borderColor,
                                          ),
                                  ),
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: done ? _forestGreen : _surfaceBg,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: done
                                            ? _forestGreen
                                            : _borderColor,
                                        width: isCurrent ? 2.5 : 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      done
                                          ? Icons.check_rounded
                                          : Icons.radio_button_unchecked,
                                      size: 15,
                                      color: done ? Colors.white : _textMuted,
                                    ),
                                  ),
                                  Expanded(
                                    child: i == steps.length - 1
                                        ? const SizedBox.shrink()
                                        : Container(
                                            height: 2.5,
                                            color: i < activeStep
                                                ? _forestGreen
                                                : _borderColor,
                                          ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                steps[i],
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: done
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: done ? _textDark : _textMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
