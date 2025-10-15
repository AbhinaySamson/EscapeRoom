import 'dart:math';
import 'package:flutter/material.dart';

// Import the start screen for the app's entry point
import 'start_screen.dart'; 
// Import the door selection logic
import 'door_selection.dart';

void main() {
  runApp(EscapeRoomApp());
}

class EscapeRoomApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Escape Room Simulator (Modular)',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        fontFamily: 'Roboto',
      ),
      // --- Routing Table ---
      initialRoute: '/',
      routes: {
        '/': (context) => const StartScreen(), // The first screen shown
        '/controller': (context) => EscapeRoomController(), // The main game controller
      },
    );
  }
}

// Central state controller: Manages persistent game data
class EscapeRoomController extends StatefulWidget {
  @override
  _EscapeRoomControllerState createState() => _EscapeRoomControllerState();
}

class _EscapeRoomControllerState extends State<EscapeRoomController> {
  // State 1: How many games the user has completed (attempts count)
  int _gamesCompleted = 0;
  
  // State 2: The number of doors currently displayed (dynamic: 2 to 5)
  int _numberOfDoors = 3;

  final Random _random = Random();

  // --- Dynamic Background Logic ---
  // The background gradient shifts based on the number of completed games,
  // making the room look progressively darker/more tense.
  LinearGradient _getDynamicBackground() {
    // 0 Games: Slightly menacing red
    Color startColor = const Color.fromARGB(255, 60, 0, 0); 
    Color endColor = const Color.fromARGB(255, 100, 0, 0);

    // 1-2 Games: Deeper red/maroon
    if (_gamesCompleted >= 1) {
      startColor = const Color.fromARGB(255, 30, 0, 0); 
      endColor = const Color.fromARGB(255, 60, 0, 0); 
    }
    
    // 3+ Games (Escape is possible): Near-black, maximum tension
    if (_gamesCompleted >= 3) {
      startColor = Colors.black; 
      endColor = const Color.fromARGB(255, 20, 0, 0);
    }

    return LinearGradient(
      colors: [startColor, endColor],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // Called by DoorSelectionScreen when a mini-game is completed and they return
  void _onGameCompleted() {
    setState(() {
      _gamesCompleted++;
      // Set a new random number of doors for the next turn (2 to 5)
      _numberOfDoors = _random.nextInt(4) + 2;
    });
  }

  // Called when the escape door is selected
  void _onEscape() {
    // Navigate to the success screen and replace the current route
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => EscapeSuccessScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pass the state, callbacks, AND the current background to the door UI
    return DoorSelectionScreen(
      gamesCompleted: _gamesCompleted,
      numberOfDoors: _numberOfDoors,
      onGameCompleted: _onGameCompleted,
      onEscape: _onEscape,
      background: _getDynamicBackground(), // Pass the dynamic gradient
    );
  }
}

class EscapeSuccessScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_open, size: 120, color: Colors.greenAccent),
              const SizedBox(height: 20),
              const Text(
                "🎉 You Escaped the Room! 🎉",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // Restart the entire game by routing back to the initial splash screen
                  Navigator.pushNamedAndRemoveUntil(
                    context, 
                    '/', // Go back to the StartScreen
                    (route) => false, // Remove all previous routes
                  );
                },
                child: const Text("Play Again"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
