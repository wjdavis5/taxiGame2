import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../taxi_game.dart';

/// Traffic vehicle component
class Vehicle extends PositionComponent with HasGameRef<TaxiGame> {
  final bool isOncoming; // True if moving up (oncoming), false if moving down (same direction)
  final double speed;
  final VehicleType type;
  
  // Visual
  late Paint _bodyPaint;
  final Paint _windowPaint = Paint()..color = Colors.lightBlueAccent;
  final Paint _wheelPaint = Paint()..color = Colors.black;
  
  Vehicle({
    required this.isOncoming,
    required this.speed,
    required this.type,
    required Vector2 position,
  }) {
    this.position = position;
    size = type == VehicleType.car 
        ? Vector2(45.0, 90.0) 
        : Vector2(50.0, 110.0); // Trucks are slightly larger
    anchor = Anchor.center;
    
    // Set color based on type and direction
    _bodyPaint = Paint()..color = _getVehicleColor();
  }

  Color _getVehicleColor() {
    final random = Random(position.x.toInt() + position.y.toInt());
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      const Color(0xFF800080), // Purple
      Colors.orange,
    ];
    return colors[random.nextInt(colors.length)];
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Safety check: only update if game and taxi are loaded
    if (!game.isLoaded) return;
    
    final taxiSpeed = game.taxi.velocity;
    
    if (isOncoming) {
      // Oncoming traffic: their speed + taxi speed (relative motion)
      // They're driving toward us, so they appear to approach faster
      final relativeSpeed = speed + taxiSpeed;
      position.y += relativeSpeed * dt;
      
      // Remove if off screen (bottom)
      if (position.y > gameHeight + size.y) {
        removeFromParent();
      }
    } else {
      // Same-direction traffic: taxi speed - their speed difference
      // If taxi is faster, vehicles appear to move backward (we're catching up)
      // If they're faster, they appear to move forward (pulling away)
      final relativeSpeed = taxiSpeed - speed;
      position.y += relativeSpeed * dt;
      
      // Remove if off screen (top or bottom)
      if (position.y > gameHeight + size.y || position.y < -size.y) {
        removeFromParent();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Save canvas state for rotation
    canvas.save();
    
    // Rotate if oncoming (facing up)
    if (isOncoming) {
      canvas.rotate(pi);
    }
    
    // Draw vehicle body
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: size.x * 0.8,
      height: size.y * 0.9,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      _bodyPaint,
    );
    
    // Draw windshield
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(0, -12),
        width: size.x * 0.6,
        height: size.y * 0.15,
      ),
      _windowPaint,
    );
    
    // Draw rear window
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(0, 12),
        width: size.x * 0.6,
        height: size.y * 0.12,
      ),
      _windowPaint,
    );
    
    // Draw wheels
    final wheelWidth = size.x * 0.2;
    final wheelHeight = size.y * 0.12;
    
    // Front wheels
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(-size.x * 0.35, -size.y * 0.25),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.x * 0.35, -size.y * 0.25),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    
    // Rear wheels
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(-size.x * 0.35, size.y * 0.25),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.x * 0.35, size.y * 0.25),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    
    canvas.restore();
  }

  /// Get collision rectangle for this vehicle
  Rect get collisionRect {
    return Rect.fromCenter(
      center: Offset(position.x, position.y),
      width: size.x * 0.7,
      height: size.y * 0.8,
    );
  }
}

/// Vehicle types
enum VehicleType {
  car,
  truck,
}
