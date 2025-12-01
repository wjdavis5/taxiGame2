# taxi_game

Taxi Game is a 2d continuous vertical scroller game written in Flutter withe Flame game engine.

## Game platforms

Targets the following platforms

 - web
 - mobile  - android / ios
 - desktop - linux / mac / windows

## Game Layout

 - A 2d city.
 - A single 2 lane road with buildings on both sides
 - A single taxi
 - 2 lane road with oncoming traffic in left lane and normal flow taffic in the right lane

 ## Game controls

  - The taxi drives in the right lane, but can move between lanes
  - The taxi is controlled by a coninuous press, moving up accelerates, moving back brakes, and left/right provides lateral movements
  - Making contact with any other vehicle is a crash and ends game play

## Game play

 - The taxi drives with the flow of traffic avoiding making contact with other vehicles
 - Traffic is randomly generated
 - Passengers occasionaly appear on the right - if the taxi stops in front of a passenger they enter the taxi
 - Picked up passengers have a predetermined desitation.
 - Stopping at a destiation drops off the passenger and awards the driver $50 in taxi fare
 - the faster they delivery of the passenger to the destination determines the taxi drivers tip