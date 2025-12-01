import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../taxi_game.dart';

/// Passenger waiting to be picked up
class Passenger extends PositionComponent with HasGameRef<TaxiGame> {
  final double destinationY; // Where passenger wants to go
  
  final Paint _bodyPaint = Paint()..color = Colors.blue;
  final Paint _headPaint = Paint()..color = Colors.pinkAccent;
  final Paint _circlePaint = Paint()
    ..color = Colors.green.withOpacity(0.3)
    ..style = PaintingStyle.fill;
  final Paint _circleStrokePaint = Paint()
    ..color = Colors.green
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  
  bool isWaitingForPickup = true;
  
  Passenger({
    required Vector2 position,
    required this.destinationY,
  }) {
    this.position = position;
    size = Vector2(30.0, 40.0);
    anchor = Anchor.center;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (!isWaitingForPickup) {
      return;
    }
    
    // Scroll passenger with road (relative motion)
    final taxiSpeed = game.taxi.velocity;
    position.y += taxiSpeed * dt;
    
    // Remove if off screen and clear from game
    if (position.y > gameHeight + 100) {
      // Clear the current passenger reference in game
      if (game.currentPassenger == this) {
        game.currentPassenger = null;
      }
      removeFromParent();
      return;
    }
    
    // Check for pickup
    _checkPickup();
  }

  void _checkPickup() {
    final taxi = game.taxi;
    final distance = (taxi.position - position).length;
    
    // If taxi is close enough and stopped, pick up passenger
    if (distance < pickupRadius && taxi.isStopped && !taxi.hasPassenger) {
      game.pickupPassenger(this);
      isWaitingForPickup = false;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!isWaitingForPickup) {
      return;
    }
    
    // Draw pickup radius circle
    canvas.drawCircle(Offset.zero, pickupRadius, _circlePaint);
    canvas.drawCircle(Offset.zero, pickupRadius, _circleStrokePaint);
    
    // Draw simple person shape
    // Head
    canvas.drawCircle(
      const Offset(0, -10),
      8,
      _headPaint,
    );
    
    // Body
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(0, 5),
        width: 12,
        height: 20,
      ),
      _bodyPaint,
    );
    
    // Arms
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(-10, 0),
        width: 8,
        height: 4,
      ),
      _bodyPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(10, 0),
        width: 8,
        height: 4,
      ),
      _bodyPaint,
    );
    
    // Legs
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(-4, 18),
        width: 4,
        height: 10,
      ),
      _bodyPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(4, 18),
        width: 4,
        height: 10,
      ),
      _bodyPaint,
    );
  }
}
