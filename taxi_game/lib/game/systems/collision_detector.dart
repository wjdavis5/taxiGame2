import 'package:flutter/material.dart';
import '../components/taxi.dart';
import '../components/vehicle.dart';

/// System for detecting collisions between the taxi and other vehicles
class CollisionDetector {
  /// Check if taxi collides with any vehicle
  bool checkCollision(Taxi taxi, List<Vehicle> vehicles) {
    final taxiRect = _getTaxiCollisionRect(taxi);
    
    for (final vehicle in vehicles) {
      if (_rectsIntersect(taxiRect, vehicle.collisionRect)) {
        return true;
      }
    }
    
    return false;
  }

  Rect _getTaxiCollisionRect(Taxi taxi) {
    return Rect.fromCenter(
      center: Offset(taxi.position.x, taxi.position.y),
      width: taxi.size.x * 0.7,
      height: taxi.size.y * 0.8,
    );
  }

  bool _rectsIntersect(Rect a, Rect b) {
    return a.left < b.right &&
           a.right > b.left &&
           a.top < b.bottom &&
           a.bottom > b.top;
  }
}
