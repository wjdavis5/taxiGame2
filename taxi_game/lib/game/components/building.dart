import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../taxi_game.dart';

/// Building component for parallax background
class Building extends PositionComponent with HasGameRef<TaxiGame> {
  final int buildingType;
  final double buildingHeight;
  final Color buildingColor;
  final bool isLeftSide;
  
  Building({
    required Vector2 position,
    required this.isLeftSide,
  })  : buildingType = Random().nextInt(3),
        buildingHeight = 80.0 + Random().nextDouble() * 100.0,
        buildingColor = _randomBuildingColor() {
    this.position = position;
    size = Vector2(buildingWidth, buildingHeight);
    anchor = Anchor.bottomCenter;
  }

  static Color _randomBuildingColor() {
    final colors = [
      const Color(0xFF8B4513), // Brown
      const Color(0xFF696969), // Dark gray
      const Color(0xFF708090), // Slate gray
      const Color(0xFF556B2F), // Dark olive
      const Color(0xFF8B7355), // Burlywood
    ];
    return colors[Random().nextInt(colors.length)];
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Safety check: only scroll if game and taxi are loaded
    if (!game.isLoaded) return;
    
    final taxiVelocity = game.taxi.velocity;
    
    // Only scroll if taxi is moving
    if (taxiVelocity == 0) return;
    
    // Scroll building slower than road for parallax effect
    final scrollSpeed = taxiVelocity * 0.6;
    position.y += scrollSpeed * dt;
    
    // Remove if off screen
    if (position.y > gameHeight + buildingHeight) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final windowPaint = Paint()..color = Colors.yellow.withOpacity(0.6);
    final darkWindowPaint = Paint()..color = Colors.black.withOpacity(0.3);
    final roofPaint = Paint()..color = buildingColor.withOpacity(0.8);
    final bodyPaint = Paint()..color = buildingColor;
    
    // Draw building body
    canvas.drawRect(
      Rect.fromLTWH(
        -size.x / 2,
        -size.y,
        size.x,
        size.y,
      ),
      bodyPaint,
    );
    
    // Draw roof
    final roofPath = Path()
      ..moveTo(-size.x / 2, -size.y)
      ..lineTo(0, -size.y - 10)
      ..lineTo(size.x / 2, -size.y)
      ..close();
    canvas.drawPath(roofPath, roofPaint);
    
    // Draw windows
    final windowWidth = size.x * 0.15;
    final windowHeight = 12.0;
    final windowSpacingY = 18.0;
    final windowsPerRow = 3;
    final windowSpacingX = (size.x - (windowsPerRow * windowWidth)) / (windowsPerRow + 1);
    
    for (double y = -size.y + 15; y < -20; y += windowSpacingY) {
      for (int i = 0; i < windowsPerRow; i++) {
        final x = -size.x / 2 + windowSpacingX + i * (windowWidth + windowSpacingX);
        
        // Randomly light or dark windows
        final isLit = Random().nextDouble() > 0.3;
        canvas.drawRect(
          Rect.fromLTWH(x, y, windowWidth, windowHeight),
          isLit ? windowPaint : darkWindowPaint,
        );
      }
    }
    
    // Draw building outline
    final outlinePaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRect(
      Rect.fromLTWH(
        -size.x / 2,
        -size.y,
        size.x,
        size.y,
      ),
      outlinePaint,
    );
  }
}

/// Manager for spawning buildings
class BuildingManager extends Component with HasGameRef<TaxiGame> {
  double _timeSinceLastSpawn = 0.0;
  final double _spawnInterval = 1.5; // Spawn building every 1.5 seconds
  final List<Building> _buildings = [];

  @override
  void update(double dt) {
    super.update(dt);
    
    // Safety check: only spawn if game is loaded
    if (!game.isLoaded) return;
    
    _timeSinceLastSpawn += dt;
    
    if (_timeSinceLastSpawn >= _spawnInterval) {
      _spawnBuildings();
      _timeSinceLastSpawn = 0.0;
    }
    
    // Clean up off-screen buildings
    _buildings.removeWhere((building) => !building.isMounted);
  }

  void _spawnBuildings() {
    // Spawn building on left side
    final leftX = (gameWidth - roadWidth) / 2 - buildingWidth / 2 - 10;
    final leftBuilding = Building(
      position: Vector2(leftX, -50),
      isLeftSide: true,
    );
    leftBuilding.priority = 1; // Same as building manager
    _buildings.add(leftBuilding);
    game.add(leftBuilding);
    
    // Spawn building on right side
    final rightX = (gameWidth + roadWidth) / 2 + buildingWidth / 2 + 10;
    final rightBuilding = Building(
      position: Vector2(rightX, -50),
      isLeftSide: false,
    );
    rightBuilding.priority = 1; // Same as building manager
    _buildings.add(rightBuilding);
    game.add(rightBuilding);
  }

  void reset() {
    for (final building in _buildings.toList()) {
      building.removeFromParent();
    }
    _buildings.clear();
    _timeSinceLastSpawn = 0.0;
  }
}
