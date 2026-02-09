import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:math';

class LocationService {
  // Demander la permission de localisation
  Future<bool> requestPermission() async {
    try {
      print('📍 Demande permission localisation...');

      // Vérifier si le service est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Service de localisation désactivé');
        return false;
      }

      // Vérifier la permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('❌ Permission refusée');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('❌ Permission refusée définitivement');
        return false;
      }

      print('✅ Permission accordée');
      return true;
    } catch (e) {
      print('❌ Erreur permission: $e');
      return false;
    }
  }

  // Récupérer la position actuelle
  Future<Position?> getCurrentPosition() async {
    try {
      print('📍 Récupération position...');

      bool hasPermission = await requestPermission();
      if (!hasPermission) return null;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      print('✅ Position: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('❌ Erreur récupération position: $e');
      return null;
    }
  }

  // Calculer la distance entre deux points (en km)
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    // Formule Haversine
    const double earthRadius = 6371; // Rayon de la Terre en km

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    double distance = earthRadius * c;

    print('📏 Distance calculée: ${distance.toStringAsFixed(2)} km');
    return distance;
  }

  // Convertir degrés en radians
  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Obtenir l'adresse depuis les coordonnées (reverse geocoding)
  Future<String?> getAddressFromCoordinates(double lat, double lon) async {
    try {
      print('📍 Récupération adresse pour: $lat, $lon');

      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);

      if (placemarks.isEmpty) {
        print('❌ Aucune adresse trouvée');
        return null;
      }

      Placemark place = placemarks[0];
      String address = '${place.street}, ${place.locality}, ${place.country}';

      print('✅ Adresse: $address');
      return address;
    } catch (e) {
      print('❌ Erreur récupération adresse: $e');
      return null;
    }
  }

  // Obtenir les coordonnées depuis une adresse (geocoding)
  Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      print('📍 Recherche coordonnées pour: $address');

      List<Location> locations = await locationFromAddress(address);

      if (locations.isEmpty) {
        print('❌ Aucune coordonnée trouvée');
        return null;
      }

      Location location = locations[0];
      Position position = Position(
        latitude: location.latitude,
        longitude: location.longitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );

      print('✅ Coordonnées: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('❌ Erreur recherche coordonnées: $e');
      return null;
    }
  }

  // Vérifier si un point est dans un rayon donné
  bool isWithinRadius(
    double centerLat,
    double centerLon,
    double pointLat,
    double pointLon,
    double radiusKm,
  ) {
    double distance = calculateDistance(
      centerLat,
      centerLon,
      pointLat,
      pointLon,
    );
    bool isWithin = distance <= radiusKm;

    print('🎯 Dans le rayon de ${radiusKm}km: $isWithin');
    return isWithin;
  }
}
