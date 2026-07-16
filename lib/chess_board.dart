import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chess/chess.dart' as chess;
import 'package:chess_vectors_flutter/chess_vectors_flutter.dart';
import 'chess_game_state.dart';

class ChessBoard extends StatelessWidget {
  const ChessBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double boardSize = constraints.maxWidth;
        final double squareSize = boardSize / 8;

        return Consumer<ChessGameState>(
          builder: (context, gameState, child) {
            return Container(
              width: boardSize,
              height: boardSize,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ]
              ),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 64,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                ),
                itemBuilder: (context, index) {
                  return _buildSquare(context, index, squareSize, gameState);
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSquare(BuildContext context, int index, double size, ChessGameState state) {
    // Calculate 0-7 coordinates based on whether the player is White or Black (flips the board)
    final int rankIndex = state.isPlayingWhite ? 7 - (index ~/ 8) : index ~/ 8;
    final int fileIndex = state.isPlayingWhite ? index % 8 : 7 - (index % 8);

    final String file = String.fromCharCode('a'.codeUnitAt(0) + fileIndex);
    final String rank = (rankIndex + 1).toString();
    final String square = '$file$rank';

    final bool isLightSquare = (fileIndex + rankIndex) % 2 != 0;
    
    // Warm Editorial Palette
    final Color lightColor = const Color(0xFFE8DDD0); // Sand
    final Color darkColor = const Color(0xFF5C3D2E);  // Brown
    final Color squareColor = isLightSquare ? lightColor : darkColor;

    final piece = state.game.get(square);
    final bool isSelected = state.selectedSquare == square;
    final bool isLegalMove = state.validMovesForSelection.contains(square);
    final bool isCheck = piece?.type == chess.PieceType.KING && 
                         piece?.color == state.game.turn && 
                         state.game.in_check;

    return GestureDetector(
      onTap: () => state.selectSquare(square),
      child: Stack(
        children: [
          // 1. Base square background
          Container(
            color: squareColor,
          ),
          
          // 2. Selection Glow (Tan)
          if (isSelected)
            Container(
              color: const Color(0xFFC9B99E).withValues(alpha: 0.6), 
            ),
            
          // 3. King in Check (Rust radial gradient)
          if (isCheck)
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFA85535).withValues(alpha: 0.9), 
                    Colors.transparent,
                  ],
                  radius: 0.7,
                )
              ),
            ),
            
          // 4. Chess Piece Vector
          if (piece != null)
            Center(
              child: _getPieceWidget(piece, size * 0.85),
            ),
            
          // 5. Valid Move Highlights (Terracotta)
          if (isLegalMove)
            Center(
              child: Container(
                width: piece != null ? size * 0.95 : size * 0.3,
                height: piece != null ? size * 0.95 : size * 0.3,
                decoration: BoxDecoration(
                  color: piece != null ? Colors.transparent : const Color(0xFFC4724A).withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                  border: piece != null 
                      ? Border.all(color: const Color(0xFFC4724A).withValues(alpha: 0.6), width: 4)
                      : null,
                ),
              ),
            ),
            
          // 6. Coordinates (Only drawn on the outer edges)
          if (fileIndex == 0) // 1-8 Rank Labels
             Positioned(
               top: 2,
               left: 3,
               child: Text(
                 rank,
                 style: TextStyle(
                   color: isLightSquare ? darkColor : lightColor,
                   fontSize: 10,
                   fontWeight: FontWeight.w600,
                 ),
               ),
             ),
          if (rankIndex == 0) // A-H File Labels
             Positioned(
               bottom: 2,
               right: 3,
               child: Text(
                 file,
                 style: TextStyle(
                   color: isLightSquare ? darkColor : lightColor,
                   fontSize: 10,
                   fontWeight: FontWeight.w600,
                 ),
               ),
             ),
        ],
      ),
    );
  }

  /// Returns the corresponding SVG widget from chess_vectors_flutter
  Widget _getPieceWidget(chess.Piece piece, double size) {
    if (piece.color == chess.Color.WHITE) {
      switch (piece.type) {
        case chess.PieceType.PAWN: return WhitePawn(size: size);
        case chess.PieceType.KNIGHT: return WhiteKnight(size: size);
        case chess.PieceType.BISHOP: return WhiteBishop(size: size);
        case chess.PieceType.ROOK: return WhiteRook(size: size);
        case chess.PieceType.QUEEN: return WhiteQueen(size: size);
        case chess.PieceType.KING: return WhiteKing(size: size);
      }
    } else {
      switch (piece.type) {
        case chess.PieceType.PAWN: return BlackPawn(size: size);
        case chess.PieceType.KNIGHT: return BlackKnight(size: size);
        case chess.PieceType.BISHOP: return BlackBishop(size: size);
        case chess.PieceType.ROOK: return BlackRook(size: size);
        case chess.PieceType.QUEEN: return BlackQueen(size: size);
        case chess.PieceType.KING: return BlackKing(size: size);
      }
    }
    return const SizedBox();
  }
}
