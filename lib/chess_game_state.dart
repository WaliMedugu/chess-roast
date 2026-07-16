import 'package:flutter/foundation.dart';
import 'package:chess/chess.dart' as chess;
import 'stockfish_service.dart';
import 'roast_engine.dart';

class ChessGameState extends ChangeNotifier {
  final _chess = chess.Chess();
  late final StockfishService _stockfishService;
  final RoastEngine _roastEngine = RoastEngine();

  // --- Configuration ---
  int engineLevel = 3; // 1 to 8
  bool isPlayingWhite = true;

  // --- UI State ---
  String? selectedSquare;
  List<String> validMovesForSelection = [];
  String currentRoast = "Let's see what you've got, human.";
  List<String> moveHistory = [];
  
  // --- Engine Eval Tracking ---
  int _lastEval = 0;
  DateTime? _turnStartTime;

  ChessGameState() {
    _stockfishService = StockfishService();
    _stockfishService.onBestMove = _onEngineMove;
    _stockfishService.onEvaluation = _onEngineEval;
    _turnStartTime = DateTime.now();
  }

  // --- Getters ---
  String get fen => _chess.fen;
  chess.Chess get game => _chess;
  bool get isGameOver => _chess.in_checkmate || _chess.in_draw || _chess.in_stalemate;
  
  void startNewGame() {
    _chess.reset();
    selectedSquare = null;
    validMovesForSelection = [];
    moveHistory = [];
    _lastEval = 0;
    currentRoast = "A fresh start. Try not to ruin it immediately.";
    _turnStartTime = DateTime.now();
    
    if (!isPlayingWhite) {
      _triggerEngineTurn();
    }
    
    notifyListeners();
  }

  void undoMove() {
    if (_chess.history.isNotEmpty) {
      _chess.undo(); // Undo engine
      if (_chess.history.isNotEmpty && _chess.turn == (isPlayingWhite ? chess.Color.WHITE : chess.Color.BLACK)) {
        _chess.undo(); // Undo player
      } else if (_chess.turn != (isPlayingWhite ? chess.Color.WHITE : chess.Color.BLACK)) {
         _chess.undo(); // Ensure it's player's turn
      }
    }
    selectedSquare = null;
    validMovesForSelection = [];
    currentRoast = "Undoing mistakes, are we? Coward.";
    _turnStartTime = DateTime.now();
    notifyListeners();
  }

  void setLevel(int level) {
    engineLevel = level;
    notifyListeners();
  }

  void toggleSide() {
    isPlayingWhite = !isPlayingWhite;
    startNewGame();
  }

  void selectSquare(String square) {
    if (isGameOver) return;
    
    // Only allow interaction if it's the player's turn
    final isPlayerTurn = _chess.turn == (isPlayingWhite ? chess.Color.WHITE : chess.Color.BLACK);
    if (!isPlayerTurn) return;

    if (selectedSquare == square) {
      // Deselect
      selectedSquare = null;
      validMovesForSelection = [];
    } else {
      // Check if clicking on a valid move destination for a previously selected piece
      if (selectedSquare != null && validMovesForSelection.contains(square)) {
        _makePlayerMove(selectedSquare!, square);
        return;
      }
      
      // Select new piece
      final piece = _chess.get(square);
      if (piece != null && piece.color == _chess.turn) {
        selectedSquare = square;
        final moves = _chess.moves({'square': square, 'verbose': true});
        validMovesForSelection = List<String>.from(moves.map((m) => m['to'].toString()));
      } else {
        selectedSquare = null;
        validMovesForSelection = [];
      }
    }
    notifyListeners();
  }

  void _makePlayerMove(String from, String to) {
    final isCapture = _chess.get(to) != null;
    
    // Defaulting to Queen promotion for simplicity in this prototype
    final success = _chess.move({'from': from, 'to': to, 'promotion': 'q'});
    
    if (success) {
      selectedSquare = null;
      validMovesForSelection = [];
      moveHistory.add("${isPlayingWhite ? "W" : "B"}: $from$to");

      _evaluatePlayerMove(isCapture);

      if (!isGameOver) {
        _triggerEngineTurn();
      } else {
        _handleGameOver();
      }
      notifyListeners();
    }
  }

  void _evaluatePlayerMove(bool isCapture) {
    final now = DateTime.now();
    final secondsTaken = _turnStartTime != null ? now.difference(_turnStartTime!).inSeconds : 0;
    
    if (_chess.in_check) {
      currentRoast = _roastEngine.getRoast(GameEvent.check);
    } else if (secondsTaken > 15) {
      currentRoast = _roastEngine.getRoast(GameEvent.slowMove);
    } else if (isCapture) {
      currentRoast = _roastEngine.getRoast(GameEvent.capture);
    }
    // Blunders/mistakes will be evaluated once Stockfish returns the new position score.
  }

  void _triggerEngineTurn() {
    _stockfishService.setPositionAndGo(_chess.fen, engineLevel);
  }

  void _onEngineEval(int centipawns) {
    // Engine evaluation is relative to the side to move (engine's side).
    // Positive means engine is winning, negative means player is winning.
    // We negate it to always view the score from the player's perspective.
    int playerEval = -centipawns; 
    
    final evalShift = playerEval - _lastEval;
    
    // Thresholds for roasts
    if (evalShift < -150) {
      currentRoast = _roastEngine.getRoast(GameEvent.blunder);
      notifyListeners();
    } else if (evalShift < -50 && evalShift >= -150) {
      currentRoast = _roastEngine.getRoast(GameEvent.mistake);
      notifyListeners();
    } else if (evalShift > 100) {
      currentRoast = _roastEngine.getRoast(GameEvent.goodMove);
      notifyListeners();
    }
    
    _lastEval = playerEval;
  }

  void _onEngineMove(String moveStr) {
    if (moveStr.length >= 4) {
      final from = moveStr.substring(0, 2);
      final to = moveStr.substring(2, 4);
      String? promotion;
      if (moveStr.length == 5) {
        promotion = moveStr.substring(4, 5);
      }
      
      final isCapture = _chess.get(to) != null;
      _chess.move({'from': from, 'to': to, 'promotion': promotion ?? 'q'});
      
      moveHistory.add("${isPlayingWhite ? "B" : "W"}: $moveStr");
      
      if (isCapture) {
        currentRoast = _roastEngine.getRoast(GameEvent.capture);
      }
      
      _turnStartTime = DateTime.now();
      
      if (isGameOver) {
        _handleGameOver();
      }
      
      notifyListeners();
    }
  }
  
  void _handleGameOver() {
    if (_chess.in_checkmate) {
      final playerWon = _chess.turn != (isPlayingWhite ? chess.Color.WHITE : chess.Color.BLACK);
      currentRoast = _roastEngine.getRoast(playerWon ? GameEvent.checkmateWin : GameEvent.checkmateLose);
    } else {
      currentRoast = _roastEngine.getRoast(GameEvent.stalemate);
    }
  }

  // --- Helpers for UI ---

  /// Returns a map of captured pieces by piece type (e.g., {'p': 2, 'n': 1}).
  /// [isWhite] True to get pieces captured by White, False for pieces captured by Black.
  Map<String, int> getCapturedPieces(bool isWhite) {
    final starting = {'p': 8, 'n': 2, 'b': 2, 'r': 2, 'q': 1};
    final current = {'p': 0, 'n': 0, 'b': 0, 'r': 0, 'q': 0};
    
    final targetColor = isWhite ? chess.Color.BLACK : chess.Color.WHITE;

    for (var file in ['a','b','c','d','e','f','g','h']) {
      for (var rank = 1; rank <= 8; rank++) {
        final piece = _chess.get('$file$rank');
        if (piece != null && piece.color == targetColor && piece.type != chess.PieceType.KING) {
          current[piece.type.name] = (current[piece.type.name] ?? 0) + 1;
        }
      }
    }

    final captured = <String, int>{};
    starting.forEach((type, count) {
      final capturedCount = count - (current[type] ?? 0);
      if (capturedCount > 0) captured[type] = capturedCount;
    });

    return captured;
  }

  @override
  void dispose() {
    _stockfishService.dispose();
    super.dispose();
  }
}
