import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// 🧪 TEST OPENSTREETMAP
/// Teste rapidement si OpenStreetMap fonctionne
void main() => runApp(const TestMapApp());

class TestMapApp extends StatelessWidget {
  const TestMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Test OpenStreetMap'),
          backgroundColor: const Color(0xFFFF6B35),
          foregroundColor: Colors.white,
        ),
        body: FlutterMap(
          options: const MapOptions(
            // Centre sur Ouagadougou
            initialCenter: LatLng(12.3714, -1.5197),
            initialZoom: 13.0,
          ),
          children: [
            // Tuiles OpenStreetMap (GRATUIT)
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.comparateur.prix_ouaga',
            ),

            // Marqueur de test
            MarkerLayer(
              markers: [
                Marker(
                  point: const LatLng(12.3714, -1.5197),
                  width: 80,
                  height: 80,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B35),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B35),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Ouagadougou',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            print('✅ OpenStreetMap fonctionne !');
          },
          backgroundColor: const Color(0xFFFF6B35),
          icon: const Icon(Icons.check_circle, color: Colors.white),
          label: const Text(
            'Ça marche !',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
