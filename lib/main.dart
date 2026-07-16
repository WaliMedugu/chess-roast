import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'chess_game_state.dart';
import 'chess_board.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ChessGameState(),
      child: const ChessRoastApp(),
    ),
  );
}

class ChessRoastApp extends StatelessWidget {
  const ChessRoastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chess Roast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF6F0), // Cream
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.playfairDisplay(
            color: const Color(0xFF2A1F17), // Dark
            fontSize: 26,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
          ),
        ),
        textTheme: TextTheme(
          bodyLarge: GoogleFonts.lora(color: const Color(0xFF3D2B1F)), // Text
          bodyMedium: GoogleFonts.lora(color: const Color(0xFF3D2B1F)),
          labelLarge: GoogleFonts.dmMono(color: const Color(0xFF2A1F17)),
        ),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chess Roast'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              
              // Roast Bubble & Opponent Profile
              const OpponentSection(),
              
              const SizedBox(height: 24),
              
              // The Board
              const Expanded(
                child: Center(
                  child: ChessBoard(),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Player Profile
              const PlayerSection(),
              
              const SizedBox(height: 24),
              
              // Action Bar
              const ActionBar(),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class OpponentSection extends StatelessWidget {
  const OpponentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChessGameState>(
      builder: (context, state, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The Roast Bubble
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF9F4), // Warm White
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8DDD0), width: 1.5), // Sand border
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              ),
              child: Text(
                state.currentRoast,
                style: GoogleFonts.lora(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF3D2B1F), // Text
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Profile Row
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF2A1F17), // Dark
                  radius: 22,
                  child: Icon(Icons.smart_toy_rounded, color: const Color(0xFFFAF6F0), size: 22),
                ),
                const SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STOCKFISH',
                        style: GoogleFonts.dmMono(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Level ${state.engineLevel}',
                        style: GoogleFonts.dmMono(
                          color: const Color(0xFF7A5C4A), // Text Light
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Captured indicator placeholder
                _buildCapturedBadge(state.getCapturedPieces(false)),
              ],
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildCapturedBadge(Map<String, int> captured) {
    int total = captured.values.fold(0, (sum, val) => sum + val);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8DDD0), // Sand
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '+$total',
        style: GoogleFonts.dmMono(
          color: const Color(0xFF3D2B1F),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class PlayerSection extends StatelessWidget {
  const PlayerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChessGameState>(
      builder: (context, state, child) {
        return Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFC4724A), // Terracotta
              radius: 22,
              child: Text(
                "P1",
                style: GoogleFonts.dmMono(
                  color: const Color(0xFFFAF6F0),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HUMAN',
                    style: GoogleFonts.dmMono(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            
            // Captured indicator
            _buildCapturedBadge(state.getCapturedPieces(true)),
          ],
        );
      },
    );
  }

  Widget _buildCapturedBadge(Map<String, int> captured) {
    int total = captured.values.fold(0, (sum, val) => sum + val);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8DDD0), // Sand
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '+$total',
        style: GoogleFonts.dmMono(
          color: const Color(0xFF3D2B1F),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChessGameState>(
      builder: (context, state, child) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: const Color(0xFFE8DDD0), width: 1.5),
            )
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton(
                icon: Icons.undo,
                label: "UNDO",
                onTap: state.undoMove,
              ),
              _buildActionButton(
                icon: Icons.refresh,
                label: "NEW GAME",
                onTap: state.startNewGame,
                isPrimary: true,
              ),
              _buildActionButton(
                icon: Icons.swap_vert,
                label: "FLIP",
                onTap: state.toggleSide,
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildActionButton({
    required IconData icon, 
    required String label, 
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    final color = isPrimary ? const Color(0xFFC4724A) : const Color(0xFF2A1F17); // Terracotta : Dark
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.dmMono(
                color: color,
                fontSize: 11,
                fontWeight: isPrimary ? FontWeight.bold : FontWeight.w500,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
