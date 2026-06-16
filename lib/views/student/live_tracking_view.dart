import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/realtime_db_service.dart';
import '../../services/location_service.dart';
import '../shared/components.dart';

class LiveTrackingView extends StatefulWidget {
  final String tutorId;
  final String tutorName;

  const LiveTrackingView({
    Key? key,
    required this.tutorId,
    required this.tutorName,
  }) : super(key: key);

  @override
  _LiveTrackingViewState createState() => _LiveTrackingViewState();
}

class _LiveTrackingViewState extends State<LiveTrackingView> {
  final RealtimeDbService _dbService = RealtimeDbService();
  final LocationService _locationService = LocationService();
  
  GoogleMapController? _mapController;
  Position? _studentPosition;
  LatLng? _tutorLatLng;
  
  final Map<MarkerId, Marker> _markers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initTracking();
  }

  void _initTracking() async {
    // 1. Get student current position
    Position? pos = await _locationService.getCurrentLocation();
    if (pos != null) {
      setState(() {
        _studentPosition = pos;
        _markers[const MarkerId('student')] = Marker(
          markerId: const MarkerId('student'),
          position: LatLng(pos.latitude, pos.longitude),
          infoWindow: const InfoWindow(title: 'My Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        );
      });
    }

    // 2. Stream tutor updates from Firebase Realtime DB
    _dbService.streamTutorLocation(widget.tutorId).listen((coords) {
      if (coords != null) {
        LatLng tutorCoords = LatLng(coords['latitude']!, coords['longitude']!);
        
        setState(() {
          _tutorLatLng = tutorCoords;
          _isLoading = false;
          _markers[const MarkerId('tutor')] = Marker(
            markerId: const MarkerId('tutor'),
            position: tutorCoords,
            infoWindow: InfoWindow(title: '${widget.tutorName} (Tutor)'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
          );
        });

        // Re-center map to capture both markers
        _zoomToFit();
      }
    });
  }

  void _zoomToFit() {
    if (_mapController == null || _studentPosition == null || _tutorLatLng == null) return;

    LatLng studentCoords = LatLng(_studentPosition!.latitude, _studentPosition!.longitude);
    
    LatLngBounds bounds;
    if (studentCoords.latitude > _tutorLatLng!.latitude) {
      bounds = LatLngBounds(
        southwest: LatLng(_tutorLatLng!.latitude, _tutorLatLng!.longitude < studentCoords.longitude ? _tutorLatLng!.longitude : studentCoords.longitude),
        northeast: LatLng(studentCoords.latitude, _tutorLatLng!.longitude > studentCoords.longitude ? _tutorLatLng!.longitude : studentCoords.longitude),
      );
    } else {
      bounds = LatLngBounds(
        southwest: LatLng(studentCoords.latitude, studentCoords.longitude < _tutorLatLng!.longitude ? studentCoords.longitude : _tutorLatLng!.longitude),
        northeast: LatLng(_tutorLatLng!.latitude, studentCoords.longitude > _tutorLatLng!.longitude ? studentCoords.longitude : _tutorLatLng!.longitude),
      );
    }

    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Track ${widget.tutorName}'),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Waiting for tutor GPS broadcast...'),
                ],
              ),
            )
          : Stack(
              children: [
                // Map
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _tutorLatLng ?? const LatLng(0, 0),
                    zoom: 14.0,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                    _zoomToFit();
                  },
                  markers: Set<Marker>.of(_markers.values),
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),
                
                // Overlay details card
                Positioned(
                  bottom: 24,
                  left: 20,
                  right: 20,
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Colors.indigoAccent,
                              child: Icon(Icons.directions_run, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${widget.tutorName} is en route',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  Text(
                                    _studentPosition != null && _tutorLatLng != null
                                        ? 'Distance: ${(_locationService.calculateDistance(_studentPosition!.latitude, _studentPosition!.longitude, _tutorLatLng!.latitude, _tutorLatLng!.longitude) / 1000).toStringAsFixed(1)} km away'
                                        : 'Calculating distance...',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.arrow_back),
                                label: const Text('Back to Dashboard'),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }
}
