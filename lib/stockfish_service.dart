import 'dart:async';
import 'package:stockfish/stockfish.dart';

class StockfishService {
  Stockfish? _stockfish;
  StreamSubscription<String>? _stdoutSubscription;
  
  /// Callback when the engine has finished calculating and found a best move.
  Function(String)? onBestMove;
  
  /// Callback when the engine updates the evaluation of the position.
  /// The score is in centipawns. Positive means White is winning, negative means Black.
  Function(int)? onEvaluation;

  bool _isReady = false;

  StockfishService() {
    _initEngine();
  }

  Future<void> _initEngine() async {
    try {
      // Use the async factory which guarantees the engine is ready before returning
      _stockfish = await stockfishAsync();
      _isReady = true;
      _setupCommunication();
    } catch (e) {
      // If the engine fails to start (e.g. multiple instances), we catch it here.
      print("Stockfish initialization failed: $e");
    }
  }

  void _setupCommunication() {
    if (_stockfish == null) return;
    
    _stdoutSubscription = _stockfish!.stdout.listen((line) {
      _processEngineOutput(line);
    });
    
    // Initialize the engine according to the standard UCI protocol
    _sendCommand('uci');
    _sendCommand('isready');
  }

  void _processEngineOutput(String line) {
    // 1. Check for best move output
    if (line.startsWith('bestmove')) {
      final parts = line.split(' ');
      if (parts.length > 1 && onBestMove != null) {
        onBestMove!(parts[1]);
      }
    } 
    // 2. Check for intermediate evaluation output during the search
    else if (line.startsWith('info depth')) {
      // Parse centipawn score
      if (line.contains('score cp')) {
        final regex = RegExp(r'score cp (-?\d+)');
        final match = regex.firstMatch(line);
        if (match != null && match.groupCount >= 1) {
          final score = int.tryParse(match.group(1) ?? '');
          if (score != null && onEvaluation != null) {
            onEvaluation!(score);
          }
        }
      } 
      // Parse forced mate score
      else if (line.contains('score mate')) {
        final regex = RegExp(r'score mate (-?\d+)');
        final match = regex.firstMatch(line);
        if (match != null && match.groupCount >= 1) {
          final mateIn = int.tryParse(match.group(1) ?? '');
          if (mateIn != null && onEvaluation != null) {
            // Represent mate as an overwhelmingly high centipawn score
            final sign = mateIn > 0 ? 1 : -1;
            onEvaluation!(10000 * sign);
          }
        }
      }
    }
  }

  void _sendCommand(String command) {
    if (_stockfish != null && _isReady) {
      try {
        _stockfish!.stdin = command;
      } catch (e) {
        // Suppress any stray errors if the engine state fluctuated
      }
    }
  }

  /// Sets the board state and commands the engine to calculate the next best move.
  /// [fen] The current board position in Forsyth-Edwards Notation.
  /// [level] Difficulty from 1 (fast/easy) to 8 (slow/hard). Maps to search depth.
  void setPositionAndGo(String fen, int level) {
    // Stop any ongoing search just in case
    _sendCommand('stop');
    
    // Update internal board position
    _sendCommand('position fen $fen');
    
    // Map difficulty level (1-8) to Stockfish search depth. 
    // This allows for scalable difficulty.
    final depth = (level * 2); 
    _sendCommand('go depth $depth');
  }

  void dispose() {
    _stdoutSubscription?.cancel();
    try {
      _stockfish?.dispose();
    } catch (_) {
      // The package throws an error if we call dispose while it is still starting.
      // We safely swallow it here to prevent the app from crashing on hot-restart.
    }
  }
}
