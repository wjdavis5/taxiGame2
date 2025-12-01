import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../taxi_game.dart';

/// Road component that creates an infinite scrolling effect
class Road extends PositionComponent with HasGameRef<TaxiGame> {
  final List<RoadTile> _tiles = [];
  final Paint _roadPaint = Paint()..color = const Color(0xFF505050);
  final Paint _grassPaint = Paint()..color = const Color(0xFF228B22);
  final Paint _laneMarkerPaint = Paint()..color = Colors.white;
  
  double _scrollOffset = 0.0;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    size = Vector2(gameWidth, gameHeight);
    position = Vector2.zero();
    
    // Create initial road tiles
    _createRoadTiles();
  }

  void _createRoadTiles() {
    // Create enough tiles to fill the screen plus some extra for smooth scrolling
    final int tileCount = (gameHeight / 128 + 2).ceil();
    
    for (int i = 0; i < tileCount; i++) {
      final tile = RoadTile(
        position: Vector2(
          (gameWidth - roadWidth) / 2,
          i * 128.0,
        ),
      );
      _tiles.add(tile);
      add(tile);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Scroll the road based on taxi speed (relative motion)
    // Safety check: only scroll if game and taxi are loaded
    if (!game.isLoaded) return;
    
    final scrollSpeed = game.taxi.velocity;
    
    // Only scroll if taxi is actually moving
    if (scrollSpeed == 0) return;
    
    _scrollOffset += scrollSpeed * dt;
    
    // Move all tiles down based on taxi speed
    for (final tile in _tiles) {
      tile.position.y += scrollSpeed * dt;
      
      // If a tile goes off the bottom, move it to the top
      if (tile.position.y > gameHeight) {
        tile.position.y -= _tiles.length * 128.0;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw grass background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, gameWidth, gameHeight),
      _grassPaint,
    );
    
    // Draw road base
    canvas.drawRect(
      Rect.fromLTWH(
        (gameWidth - roadWidth) / 2,
        0,
        roadWidth,
        gameHeight,
      ),
      _roadPaint,
    );
    
    super.render(canvas);
    
    // Draw lane divider (dashed line)
    _drawLaneMarkers(canvas);
  }

  void _drawLaneMarkers(Canvas canvas) {
    final double centerX = gameWidth / 2;
    double y = (_scrollOffset % (laneMarkerHeight + laneMarkerGap)) - laneMarkerHeight;
    
    while (y < gameHeight) {
      canvas.drawRect(
        Rect.fromLTWH(
          centerX - laneMarkerWidth / 2,
          y,
          laneMarkerWidth,
          laneMarkerHeight,
        ),
        _laneMarkerPaint,
      );
      y += laneMarkerHeight + laneMarkerGap;
    }
  }
}

/// Individual road tile component (for texture-based rendering if needed)
class RoadTile extends PositionComponent {
  RoadTile({required Vector2 position}) {
    this.position = position;
    size = Vector2(roadWidth, 128.0);
  }

  @override
  void render(Canvas canvas) {
    // Tiles are rendered by the parent Road component
    // This class exists for future sprite-based road tiles
  }
}
