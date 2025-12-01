import 'dart:math';
import 'package:flame/components.dart';
import '../components/vehicle.dart';
import '../utils/constants.dart';

/// System that spawns traffic vehicles
class TrafficSpawner extends Component {
  final Random _random = Random();
  
  double _timeSinceLastSpawn = 0.0;
  double _currentSpawnInterval = initialTrafficSpawnInterval;
  double _gameTime = 0.0;
  
  final List<Vehicle> _vehicles = [];
  
  @override
  void update(double dt) {
    super.update(dt);
    
    _gameTime += dt;
    _timeSinceLastSpawn += dt;
    
    // Gradually decrease spawn interval to increase difficulty
    if (_gameTime % 10 < dt) {
      _currentSpawnInterval *= difficultyIncreaseRate;
      _currentSpawnInterval = _currentSpawnInterval.clamp(
        minTrafficSpawnInterval,
        initialTrafficSpawnInterval,
      );
    }
    
    // Spawn new vehicles
    if (_timeSinceLastSpawn >= _currentSpawnInterval) {
      _spawnVehicle();
      _timeSinceLastSpawn = 0.0;
    }
  }

  void _spawnVehicle() {
    // Randomly choose which lane to spawn in
    final bool spawnInLeftLane = _random.nextBool();
    final double laneX = spawnInLeftLane ? leftLaneX : rightLaneX;
    
    // Check if lane is clear before spawning
    if (!_isLaneClear(laneX, spawnInLeftLane)) {
      return; // Don't spawn if too close to another vehicle
    }
    
    // Determine if oncoming or same direction
    final bool isOncoming = spawnInLeftLane; // Left lane = oncoming
    
    // Determine speed based on direction
    final double speed = isOncoming
        ? oncomingMinSpeed + _random.nextDouble() * (oncomingMaxSpeed - oncomingMinSpeed)
        : sameDirectionMinSpeed + _random.nextDouble() * (sameDirectionMaxSpeed - sameDirectionMinSpeed);
    
    // Randomly choose vehicle type (80% cars, 20% trucks)
    final VehicleType type = _random.nextDouble() < 0.8 
        ? VehicleType.car 
        : VehicleType.truck;
    
    // Spawn position: All vehicles spawn at the top since they all move down
    final double spawnY = -50;
    
    final vehicle = Vehicle(
      isOncoming: isOncoming,
      speed: speed,
      type: type,
      position: Vector2(laneX, spawnY),
    );
    
    _vehicles.add(vehicle);
    parent?.add(vehicle);
  }

  bool _isLaneClear(double laneX, bool isOncoming) {
    // Check if there's enough space from other vehicles in the same lane
    for (final vehicle in _vehicles) {
      if ((vehicle.position.x - laneX).abs() < 30) {
        // Same lane, check distance at top of screen
        // Since all vehicles now spawn at top and move down
        if (vehicle.position.y < vehicleMinGap) {
          return false;
        }
      }
    }
    return true;
  }

  /// Get all active vehicles
  List<Vehicle> get vehicles => _vehicles;
  
  /// Clean up vehicles that have been removed
  void cleanupRemovedVehicles() {
    _vehicles.removeWhere((vehicle) => !vehicle.isMounted);
  }

  /// Reset the spawner
  void reset() {
    _timeSinceLastSpawn = 0.0;
    _currentSpawnInterval = initialTrafficSpawnInterval;
    _gameTime = 0.0;
    _vehicles.clear();
  }
}
