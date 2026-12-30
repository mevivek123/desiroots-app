import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/places_service.dart';

class RaipurAddressField extends StatefulWidget {
  final TextEditingController addressController;
  final void Function(ResolvedAddress address)? onAddressSelected;

  const RaipurAddressField({
    super.key,
    required this.addressController,
    this.onAddressSelected,
  });

  @override
  State<RaipurAddressField> createState() => _RaipurAddressFieldState();
}

class _RaipurAddressFieldState extends State<RaipurAddressField> {
  final PlacesService _places = PlacesService();
  Timer? _debounce;

  List<PlaceSuggestion> _suggestions = [];
  bool _loadingSuggestions = false;
  bool _locatingGps = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _suggestions = [];
        _error = null;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() {
        _loadingSuggestions = true;
        _error = null;
      });
      try {
        final results = await _places.autocomplete(query);
        if (!mounted) return;
        setState(() => _suggestions = results);
      } catch (_) {
        if (!mounted) return;
        setState(() => _error = 'Could not load suggestions');
      } finally {
        if (mounted) setState(() => _loadingSuggestions = false);
      }
    });
  }

  Future<void> _selectSuggestion(PlaceSuggestion s) async {
    setState(() {
      _suggestions = [];
      _error = null;
    });
    widget.addressController.text = s.text;

    try {
      final details = await _places.getPlaceDetails(s.placeId);
      if (!mounted) return;
      if (details.formattedAddress.isNotEmpty) {
        widget.addressController.text = details.formattedAddress;
      }
      widget.onAddressSelected?.call(details);
    } catch (_) {}
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locatingGps = true;
      _error = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Please turn on Location / GPS');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final resolved = await _places.reverseGeocode(
        lat: pos.latitude,
        lon: pos.longitude,
      );

      if (!mounted) return;
      if (resolved.formattedAddress.isNotEmpty) {
        widget.addressController.text = resolved.formattedAddress;
      }
      setState(() => _suggestions = []);
      widget.onAddressSelected?.call(resolved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _locatingGps = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.addressController,
          onChanged: _onChanged,
          decoration: InputDecoration(
            labelText: 'Delivery Address (Raipur)',
            hintText: 'Type locality, road, or society...',
            border: const OutlineInputBorder(),
            suffixIcon: _locatingGps
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: 'Use current GPS location',
                    icon: const Icon(Icons.my_location),
                    onPressed: _useCurrentLocation,
                  ),
          ),
        ),
        if (_loadingSuggestions)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
            ),
          ),
        if (_suggestions.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 6),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(item.text),
                  onTap: () => _selectSuggestion(item),
                );
              },
            ),
          ),
      ],
    );
  }
}
