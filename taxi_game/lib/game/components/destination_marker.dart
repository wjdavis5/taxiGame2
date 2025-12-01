import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../taxi_game.dart';

/// Destination marker for passenger drop-off
class DestinationMarker extends PositionComponent with HasGameRef<TaxiGame> {
  final Paint _flagPaint = Paint()..color = Colors.red;
  final Paint _polePaint = Paint()..color = Colors.grey;
  final Paint _circlePaint = Paint()
    ..color = Colors.red.withOpacity(0.3)
    ..style = PaintingStyle.fill;
  final Paint _circleStrokePaint = Paint()
    ..color = Colors.red
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  
  DateTime? pickupTime;
  double initialDistance = 0.0; // Initial distance to destination
  double distanceTraveled = 0.0; // How far taxi has driven
  
  DestinationMarker({
    required Vector2 position,
  }) {
    this.position = position;
    size = Vector2(40.0, 50.0);
    anchor = Anchor.center;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Track distance traveled
    distanceTraveled += game.taxi.velocity * dt;
    
    // Scroll destination with road (relative motion)
    position.y += game.taxi.velocity * dt;
    
    // Check for drop-off (when we've traveled the full distance)
    _checkDropoff();
  }
  
  /// Get remaining distance to destination
  double get remainingDistance {
    final remaining = initialDistance - distanceTraveled;
    return remaining > 0 ? remaining : 0;
  }

  void _checkDropoff() {
    final taxi = game.taxi;
    final distance = (taxi.position - position).length;
    
    // If taxi is close enough and stopped with passenger, drop off
    if (distance < pickupRadius && taxi.isStopped && taxi.hasPassenger) {
      game.dropoffPassenger(this);
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw drop-off radius circle
    canvas.drawCircle(Offset.zero, pickupRadius, _circlePaint);
    canvas.drawCircle(Offset.zero, pickupRadius, _circleStrokePaint);
    
    // Draw flag pole
    canvas.drawRect(
      Rect.fromCenter(
        center: const Offset(0, 5),
        width: 3,
        height: 40,
      ),
      _polePaint,
    );
    
    // Draw flag
    final flagPath = Path()
      ..moveTo(-2, -15)
      ..lineTo(18, -10)
      ..lineTo(-2, -5)
      ..close();
    canvas.drawPath(flagPath, _flagPaint);
    
    // Draw flag detail lines
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.0;
    canvas.drawLine(
      const Offset(-2, -13),
      const Offset(12, -10),
      linePaint,
    );
    canvas.drawLine(
      const Offset(-2, -10),
      const Offset(12, -10),
      linePaint,
    );
    canvas.drawLine(
      const Offset(-2, -7),
      const Offset(12, -10),
      linePaint,
    );
  }
}
