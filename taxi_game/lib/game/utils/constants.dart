// Game constants and configuration

// Screen dimensions
const double gameWidth = 400.0;
const double gameHeight = 800.0;

// Road dimensions
const double roadWidth = 300.0;
const double laneWidth = 150.0;
const double laneMarkerWidth = 10.0;
const double laneMarkerHeight = 40.0;
const double laneMarkerGap = 30.0;

// Taxi properties
const double taxiWidth = 50.0;
const double taxiHeight = 100.0;
const double taxiMaxSpeed = 400.0;
const double taxiAcceleration = 200.0;
const double taxiDeceleration = 300.0;
const double taxiLaneSwitchSpeed = 400.0;

// Vehicle properties
const double vehicleMinGap = 200.0;
// Oncoming traffic (left lane): their actual driving speed (in opposite direction)
const double oncomingMinSpeed = 180.0;
const double oncomingMaxSpeed = 250.0;
// Same-direction traffic (right lane): their actual driving speed (similar to normal traffic flow)
const double sameDirectionMinSpeed = 160.0;  // Slower traffic
const double sameDirectionMaxSpeed = 220.0;  // Faster traffic
// Normal "flow" speed is around 200, matching taxi's comfortable cruising speed

// Passenger properties
const double baseFare = 50.0;
const double fastDeliveryTip = 30.0;
const double mediumDeliveryTip = 15.0;
const double slowDeliveryTip = 5.0;
const double fastDeliveryTime = 30.0;
const double mediumDeliveryTime = 60.0;
const double pickupRadius = 60.0;
const double stopSpeed = 10.0;

// Spawn rates
const double initialTrafficSpawnInterval = 3.0;
const double minTrafficSpawnInterval = 1.0;
const double passengerSpawnInterval = 15.0;
const double difficultyIncreaseRate = 0.95; // Multiply spawn interval by this every 10 seconds

// Road scrolling (now controlled by taxi speed, this is just a reference)
const double roadScrollSpeed = 200.0; // Reference: comfortable cruising speed

// Lane positions (center of each lane)
const double leftLaneX = gameWidth / 2 - laneWidth / 2;
const double rightLaneX = gameWidth / 2 + laneWidth / 2;

// Player starting position
const double playerStartY = gameHeight - 150.0;

// Building properties
const double buildingWidth = 50.0;
const double buildingScrollSpeed = roadScrollSpeed * 0.7;
