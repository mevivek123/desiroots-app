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
        _errorMessage = 'Could not verify batch right now. Check connection and retry.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _passport;
    return Scaffold(
      appBar: AppBar(title: const Text('DesiRoots')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Batch Code',
                    hintText: 'e.g. RR-MO-001',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: _lookup,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _loading ? null : () => _lookup(_controller.text),
                child: const Text('Verify'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_notFound)
            Card(
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: const Text('Batch Not Found'),
                subtitle: Text('No record found for ${_controller.text.trim().toUpperCase()}.'),
              ),
            )
          else if (_errorMessage != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.wifi_off),
                title: const Text('Verification Error'),
                subtitle: Text(_errorMessage!),
              ),
            )
          else if (p != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${p.code} • ${p.status}', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(p.productName, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Text('Pack Size: ${p.packSize}'),
                    Text('Manufacturer: ${p.manufacturer}'),
                    Text('City: ${p.city}'),
                    Text('Origin: ${p.rawMaterialOrigin}'),
                    Text('Method: ${p.productionMethod}'),
                    Text('FSSAI: ${p.fssaiReference}'),
                    Text('Packed: ${p.packingDate}  |  Best Before: ${p.bestBeforeDate}'),
                  ],
                ),
              ),
            ),
          if (p != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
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
                icon: const Icon(Icons.map_outlined),
                label: const Text('Track Delivery'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

