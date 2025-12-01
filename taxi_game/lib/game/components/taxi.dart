import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/audio_manager.dart';

/// The player-controlled taxi
class Taxi extends PositionComponent {
  // Physics
  double velocity = 0.0; // Current speed
  
  // Passenger state
  bool hasPassenger = false;
  
  // Visual
  final Paint _taxiPaint = Paint()..color = Colors.yellow;
  final Paint _windowPaint = Paint()..color = Colors.lightBlueAccent;
  final Paint _wheelPaint = Paint()..color = Colors.black;
  final Paint _passengerIndicatorPaint = Paint()..color = Colors.green;
  
  // Input state
  double _verticalInput = 0.0; // -1 to 1 (negative = brake, positive = accelerate)
  double _horizontalInput = 0.0; // -1 to 1 (negative = left, positive = right)
  
  final AudioManager _audio = AudioManager();

  Taxi() {
    size = Vector2(taxiWidth, taxiHeight);
    anchor = Anchor.center;
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // Start in right lane
    position = Vector2(rightLaneX, playerStartY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Update velocity based on vertical input
    if (_verticalInput > 0) {
      // Accelerating - press W/Up to speed up
      velocity += taxiAcceleration * _verticalInput * dt;
      velocity = velocity.clamp(0.0, taxiMaxSpeed);
    } else if (_verticalInput < 0) {
      // Braking - press S/Down to slow down (10% more aggressive)
      velocity += taxiDeceleration * 1.1 * _verticalInput * dt;
      // Can't go backwards
      if (velocity < 0) velocity = 0.0;
    }
    // NO auto-deceleration - speed stays constant when no input
    
    // Clamp velocity
    velocity = velocity.clamp(0.0, taxiMaxSpeed);
    
    // Update horizontal position based on input (continuous movement)
    if (_horizontalInput != 0) {
      position.x += taxiLaneSwitchSpeed * _horizontalInput * dt;
    }
    
    // Keep taxi within road bounds
    final double roadLeft = (gameWidth - roadWidth) / 2 + taxiWidth / 2;
    final double roadRight = (gameWidth + roadWidth) / 2 - taxiWidth / 2;
    position.x = position.x.clamp(roadLeft, roadRight);
  }

  @override
  void render(Canvas canvas) {
    // Draw taxi body (simplified top-down view)
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: size.x * 0.8,
      height: size.y * 0.9,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      _taxiPaint,
    );
    
    // Draw windshield
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(0, -15),
        width: size.x * 0.6,
        height: size.y * 0.2,
      ),
      _windowPaint,
    );
    
    // Draw rear window
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(0, 15),
        width: size.x * 0.6,
        height: size.y * 0.15,
      ),
      _windowPaint,
    );
    
    // Draw wheels
    final wheelWidth = size.x * 0.2;
    final wheelHeight = size.y * 0.15;
    
    // Front left wheel
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(-size.x * 0.35, -size.y * 0.3),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    
    // Front right wheel
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.x * 0.35, -size.y * 0.3),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    
    // Rear left wheel
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(-size.x * 0.35, size.y * 0.3),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    
    // Rear right wheel
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.x * 0.35, size.y * 0.3),
        width: wheelWidth,
        height: wheelHeight,
      ),
      _wheelPaint,
    );
    
    // Draw passenger indicator if carrying passenger
    if (hasPassenger) {
      canvas.drawCircle(
        const Offset(0, 0),
        8,
        _passengerIndicatorPaint,
      );
    }
  }

  /// Set vertical input (-1 to 1)
  void setVerticalInput(double input) {
    _verticalInput = input.clamp(-1.0, 1.0);
  }

  /// Set horizontal input (-1 to 1)
  void setHorizontalInput(double input) {
    _horizontalInput = input.clamp(-1.0, 1.0);
  }

  /// Check if taxi is stopped (for passenger pickup/dropoff)
  bool get isStopped => velocity == 0.0;
  
  /// Check if taxi is in right lane (for passenger spawning)
  bool get isInRightLane => position.x > gameWidth / 2;

  /// Get current speed as a percentage of max speed
  double get speedPercent => velocity / taxiMaxSpeed;
  
  /// Get current speed in km/h for display
  int get speedKmh => (velocity * 0.36).round();

  /// Pick up a passenger
  void pickupPassenger() {
    hasPassenger = true;
    _audio.playPickupSound();
  }

  /// Drop off a passenger
  void dropoffPassenger() {
    hasPassenger = false;
    _audio.playDropoffSound();
  }
}
