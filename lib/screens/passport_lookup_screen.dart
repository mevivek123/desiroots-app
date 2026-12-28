import 'package:flutter/material.dart';
import '../models/batch_passport.dart';
import '../services/batch_passport_service.dart';
import 'order_tracking_screen.dart';

class PassportLookupScreen extends StatefulWidget {
  const PassportLookupScreen({super.key});

  @override
  State<PassportLookupScreen> createState() => _PassportLookupScreenState();
}

class _PassportLookupScreenState extends State<PassportLookupScreen> {
  static const Color _forestGreen = Color(0xFF1B4332);
  static const Color _surfaceBg = Color(0xFFF6F8F5);
  static const Color _borderColor = Color(0xFFDDE5DC);
  static const Color _textDark = Color(0xFF1B3B2B);
  static const Color _textMuted = Color(0xFF63756A);

  final _controller = TextEditingController(text: 'RR-MO-001');
  final _service = BatchPassportService();

  bool _loading = false;
  String? _errorMessage;
  bool _notFound = false;
  BatchPassport? _passport;

  @override
  void initState() {
    super.initState();
    _lookup('RR-MO-001');
  }

  Future<void> _lookup(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) return;

    _controller.value = TextEditingValue(
      text: trimmed,
      selection: TextSelection.collapsed(offset: trimmed.length),
    );

    setState(() {
      _loading = true;
      _errorMessage = null;
      _notFound = false;
    });

    try {
      final result = await _service.fetchBatch(trimmed);
      if (!mounted) return;
      setState(() {
        _passport = result;
        _loading = false;
      });
    } on BatchNotFoundException {
      if (!mounted) return;
      setState(() {
        _passport = null;
        _notFound = true;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _passport = null;
        _errorMessage =
            'Could not verify batch right now. Check connection and retry.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  BoxDecoration _cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor),
      boxShadow: [
        BoxShadow(
          color: _forestGreen.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildLookupCard() {
    const sampleCodes = ['RR-MO-001'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: _forestGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Batch Passport Lookup',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    Text(
                      'Verify origin, FSSAI reference, and packing dates',
                      style: TextStyle(fontSize: 12, color: _textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'Batch Code',
                    hintText: 'e.g. RR-MO-001',
                    filled: true,
                    fillColor: _surfaceBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: _forestGreen,
                        width: 1.5,
                      ),
                    ),
                  ),
                  onSubmitted: _lookup,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _forestGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _loading ? null : () => _lookup(_controller.text),
                  child: const Text(
                    'Verify',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: sampleCodes
                .map(
                  (code) => ActionChip(
                    avatar: const Icon(
                      Icons.verified_outlined,
                      size: 15,
                      color: _forestGreen,
                    ),
                    label: Text(
                      'Sample: $code',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _textDark,
                      ),
                    ),
                    backgroundColor: _surfaceBg,
                    side: const BorderSide(color: _borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                    onPressed: _loading ? null : () => _lookup(code),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeCard({
    required IconData icon,
    required Color badgeBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, color: _textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _forestGreen),
          const SizedBox(width: 10),
          SizedBox(
            width: 98,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassportCard(BatchPassport p) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 14,
                      color: _forestGreen,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      p.status,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _forestGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                p.code,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            p.productName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pack Size: ${p.packSize}',
            style: const TextStyle(fontSize: 13, color: _textMuted),
          ),
          const Divider(height: 22, color: _borderColor),
          _detailRow(Icons.factory_outlined, 'Manufacturer', p.manufacturer),
          _detailRow(Icons.location_city_outlined, 'City', p.city),
          _detailRow(Icons.eco_outlined, 'Origin', p.rawMaterialOrigin),
          _detailRow(Icons.science_outlined, 'Method', p.productionMethod),
          _detailRow(Icons.badge_outlined, 'FSSAI', p.fssaiReference),
          const Divider(height: 22, color: _borderColor),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _surfaceBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PACKED',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.packingDate,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _surfaceBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BEST BEFORE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.bestBeforeDate,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _passport;
    return Scaffold(
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DesiRoots',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            Text(
              'Batch Passport Verification',
              style: TextStyle(fontSize: 11, color: Color(0xFFD8E6DF)),
            ),
          ],
        ),
        backgroundColor: _forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _buildLookupCard(),
          const SizedBox(height: 14),
          if (_loading)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: _cardDecoration(),
              child: const Center(
                child: CircularProgressIndicator(color: _forestGreen),
              ),
            )
          else if (_notFound)
            _buildNoticeCard(
              icon: Icons.error_outline_rounded,
              badgeBg: const Color(0xFFFDECEC),
              iconColor: Colors.red.shade700,
              title: 'Batch Not Found',
              subtitle:
                  'No record found for ${_controller.text.trim().toUpperCase()}.',
            )
          else if (_errorMessage != null)
            _buildNoticeCard(
              icon: Icons.wifi_off_rounded,
              badgeBg: const Color(0xFFFFF4E5),
              iconColor: Colors.orange.shade800,
              title: 'Verification Error',
              subtitle: _errorMessage!,
            )
          else if (p != null) ...[
            _buildPassportCard(p),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _forestGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderTrackingScreen(
                        orderCode: p.code,
                        service: _service,
                        initialDelivery: p.delivery,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.map_outlined, size: 20),
                label: const Text(
                  'Track Delivery',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
