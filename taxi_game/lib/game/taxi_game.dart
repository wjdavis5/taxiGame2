import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'components/road.dart';
import 'components/taxi.dart';
import 'components/passenger.dart';
import 'components/destination_marker.dart';
import 'components/building.dart';
import 'systems/traffic_spawner.dart';
import 'systems/collision_detector.dart';
import 'utils/constants.dart';
import 'utils/game_state.dart';
import 'utils/audio_manager.dart';

/// Main game class
class TaxiGame extends FlameGame with KeyboardEvents, TapCallbacks, DragCallbacks {
  // Game state
  GameState state = GameState.playing;
  
  // Score tracking
  double totalMoney = 0.0;
  int deliveriesCompleted = 0;
  
  // Components
  late Taxi taxi;
  late Road road;
  late TrafficSpawner trafficSpawner;
  late BuildingManager buildingManager;
  Passenger? currentPassenger;
  DestinationMarker? currentDestination;
  
  // Systems
  final CollisionDetector _collisionDetector = CollisionDetector();
  
  // Passenger system
  double _timeSinceLastPassenger = 0.0;
  DateTime? _pickupTime;
  
  // Audio
  final AudioManager _audio = AudioManager();
  
  // Input tracking for touch/pan
  Vector2? _panStartPosition;
  Vector2? _currentPanPosition;
  
  @override
  Color backgroundColor() => const Color(0xFF87CEEB); // Sky blue

  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // Initialize audio
    await _audio.initialize();
    
    // Set up camera with fixed resolution
    camera.viewfinder.visibleGameSize = Vector2(gameWidth, gameHeight);
    camera.viewfinder.position = Vector2(gameWidth / 2, gameHeight / 2);
    camera.viewfinder.anchor = Anchor.center;
    
    // Add road (lowest layer)
    road = Road();
    road.priority = 0;
    await add(road);
    
    // Add building manager (middle layer)
    buildingManager = BuildingManager();
    buildingManager.priority = 1;
    await add(buildingManager);
    
    // Add taxi (higher layer)
    taxi = Taxi();
    taxi.priority = 5;
    await add(taxi);
    
    // Add traffic spawner (same layer as taxi)
    trafficSpawner = TrafficSpawner();
    trafficSpawner.priority = 5;
    await add(trafficSpawner);
    
    // Spawn first passenger after a delay
    _timeSinceLastPassenger = passengerSpawnInterval - 5.0; // Spawn first one sooner
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (state != GameState.playing) {
      return;
    }
    
    // Clean up removed vehicles
    trafficSpawner.cleanupRemovedVehicles();
    
    // Check for collisions
    if (_collisionDetector.checkCollision(taxi, trafficSpawner.vehicles)) {
      gameOver();
      return;
    }
    
    // Passenger spawning
    _timeSinceLastPassenger += dt;
    if (currentPassenger == null && !taxi.hasPassenger && 
        _timeSinceLastPassenger >= passengerSpawnInterval) {
      _spawnPassenger();
      _timeSinceLastPassenger = 0.0;
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (state != GameState.playing) {
      return KeyEventResult.ignored;
    }
    
    // Always update inputs based on current key state
    // Vertical input (W/S or Up/Down arrows)
    double verticalInput = 0.0;
    if (keysPressed.contains(LogicalKeyboardKey.keyW) ||
        keysPressed.contains(LogicalKeyboardKey.arrowUp)) {
      verticalInput = 1.0;
    } else if (keysPressed.contains(LogicalKeyboardKey.keyS) ||
        keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
      verticalInput = -1.0;
    }
    
    // Horizontal input (A/D or Left/Right arrows)
    double horizontalInput = 0.0;
    if (keysPressed.contains(LogicalKeyboardKey.keyA) ||
        keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
      horizontalInput = -1.0;
    } else if (keysPressed.contains(LogicalKeyboardKey.keyD) ||
        keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
      horizontalInput = 1.0;
    }
    
    // Always set inputs (including 0 when no keys pressed)
    taxi.setVerticalInput(verticalInput);
    taxi.setHorizontalInput(horizontalInput);
    
    return KeyEventResult.handled;
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (state != GameState.playing) {
      return;
    }
    
    _panStartPosition = event.localPosition;
    _currentPanPosition = event.localPosition;
  }

  @override
  void onTapUp(TapUpEvent event) {
    _panStartPosition = null;
    _currentPanPosition = null;
    taxi.setVerticalInput(0);
    taxi.setHorizontalInput(0);
  }

  @override
  void onDragStart(DragStartEvent event) {
    if (state != GameState.playing) {
      return;
    }
    
    _panStartPosition = event.localPosition;
    _currentPanPosition = event.localPosition;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (state != GameState.playing || _panStartPosition == null) {
      return;
    }
    
    _currentPanPosition = event.localEndPosition;
    
    // Calculate input based on drag distance
    final delta = _currentPanPosition! - _panStartPosition!;
    
    // Vertical input (negative Y is up on screen = forward)
    final verticalInput = (-delta.y / 100).clamp(-1.0, 1.0);
    
    // Horizontal input
    final horizontalInput = (delta.x / 100).clamp(-1.0, 1.0);
    
    taxi.setVerticalInput(verticalInput);
    taxi.setHorizontalInput(horizontalInput);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    _panStartPosition = null;
    _currentPanPosition = null;
    taxi.setVerticalInput(0);
    taxi.setHorizontalInput(0);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    _panStartPosition = null;
    _currentPanPosition = null;
    taxi.setVerticalInput(0);
    taxi.setHorizontalInput(0);
  }

  /// Trigger game over
  void gameOver() {
    state = GameState.gameOver;
    _audio.playCrashSound();
    overlays.add('gameOver');
  }

  void _spawnPassenger() {
    // Spawn passenger on the roadside (right side of road)
    final double passengerX = (gameWidth + roadWidth) / 2 - 40;
    final double passengerY = -100.0; // Spawn off-screen at top
    
    // Random destination ahead (1500-4500 units - 3x longer for 200% increase)
    final double destinationDistance = 1500.0 + (2400.0 * (deliveriesCompleted % 5) / 5);
    final double destinationY = passengerY + destinationDistance;
    
    currentPassenger = Passenger(
      position: Vector2(passengerX, passengerY),
      destinationY: destinationY,
    );
    
    add(currentPassenger!);
  }

  /// Pick up passenger
  void pickupPassenger(Passenger passenger) {
    taxi.pickupPassenger();
    _pickupTime = DateTime.now();
    _audio.playPickupSound();
    
    // Create destination marker ahead of current position
    final double destinationX = rightLaneX;
    // Spawn destination ahead of taxi (1500-4500 units from pickup point)
    final double destinationDistance = 1500.0 + (2400.0 * (deliveriesCompleted % 5) / 5);
    final double destinationY = taxi.position.y + destinationDistance;
    
    currentDestination = DestinationMarker(
      position: Vector2(destinationX, destinationY),
    );
    currentDestination!.pickupTime = _pickupTime;
    currentDestination!.initialDistance = destinationDistance; // Set initial distance
    currentDestination!.priority = 6; // Above taxi
    
    add(currentDestination!);
    passenger.removeFromParent();
    currentPassenger = null;
  }

  /// Drop off passenger and calculate fare
  void dropoffPassenger(DestinationMarker destination) {
    if (_pickupTime == null) return;
    
    final deliveryTime = DateTime.now().difference(_pickupTime!).inSeconds;
    
    // Calculate fare based on delivery time
    double tip = slowDeliveryTip;
    if (deliveryTime < fastDeliveryTime) {
      tip = fastDeliveryTip;
    } else if (deliveryTime < mediumDeliveryTime) {
      tip = mediumDeliveryTip;
    }
    
    final totalFare = baseFare + tip;
    totalMoney += totalFare;
    deliveriesCompleted++;
    
    _audio.playCashSound();
    taxi.dropoffPassenger();
    
    destination.removeFromParent();
    currentDestination = null;
    _pickupTime = null;
  }

  /// Restart the game
  void restart() {
    // Remove game over overlay
    overlays.remove('gameOver');
    
    // Reset state
    state = GameState.playing;
    totalMoney = 0.0;
    deliveriesCompleted = 0;
    _timeSinceLastPassenger = 0.0;
    _pickupTime = null;
    
    // Remove current passenger and destination
    currentPassenger?.removeFromParent();
    currentPassenger = null;
    currentDestination?.removeFromParent();
    currentDestination = null;
    
    // Reset taxi
    taxi.position = Vector2(rightLaneX, playerStartY);
    taxi.velocity = 0.0;
    taxi.hasPassenger = false;
    
    // Clear traffic
    for (final vehicle in trafficSpawner.vehicles.toList()) {
      vehicle.removeFromParent();
    }
    trafficSpawner.reset();
    
    // Clear buildings
    buildingManager.reset();
  }

  /// Pause the game
  void pause() {
    if (state == GameState.playing) {
      state = GameState.paused;
      pauseEngine();
    }
  }

  /// Resume the game
  void resume() {
    if (state == GameState.paused) {
      state = GameState.playing;
      resumeEngine();
    }
  }
}
