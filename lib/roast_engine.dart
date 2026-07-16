import 'dart:math';

enum GameEvent {
  blunder,
  mistake,
  goodMove,
  check,
  checkmateWin,
  checkmateLose,
  stalemate,
  slowMove,
  capture,
}

class RoastEngine {
  final _random = Random();

  final Map<GameEvent, List<String>> _roasts = {
    GameEvent.blunder: [
      "Oh, a brilliant sacrifice of your dignity.",
      "Are we playing chess or are you just giving away pieces for charity?",
      "I didn't realize we were playing giveaway chess. Splendid.",
      "I've seen grandmasters blunder, but that... that was special.",
      "Did you slip, or was that actually your plan?",
      "My silicone circuits are physically hurting from that move.",
      "A bold strategy. Let's see if losing on purpose pays off.",
    ],
    GameEvent.mistake: [
      "Interesting. Inaccurate, but interesting.",
      "I suppose everyone is entitled to a slightly terrible move.",
      "I was worried for a second, then you played that.",
      "You're making this too easy for me.",
      "I think you need another cup of coffee.",
    ],
    GameEvent.goodMove: [
      "Not bad. Did you copy that from a book?",
      "Finally, a move that doesn't make me want to reboot.",
      "A decent move. I'm mildly impressed.",
      "You found the one move that doesn't immediately lose.",
    ],
    GameEvent.check: [
      "Check. Try not to panic.",
      "Watch your king. Or don't, it's faster for me.",
      "Check. I can smell the fear.",
    ],
    GameEvent.checkmateWin: [
      "You won. Must be a glitch in my matrix. Rematch?",
      "Checkmate. Enjoy this rare fleeting moment of victory.",
      "I let you win to build your confidence.",
    ],
    GameEvent.checkmateLose: [
      "Checkmate. Better luck next century.",
      "I am invincible. And you are... well, you.",
      "Did you really think a human could beat Stockfish?",
      "That was embarrassing to watch. Let's pretend this never happened.",
    ],
    GameEvent.stalemate: [
      "A draw. How incredibly tedious.",
      "Stalemate. We both wasted our time today.",
    ],
    GameEvent.slowMove: [
      "Any day now...",
      "I have calculated 40 million variations while you were staring at the board.",
      "Did you fall asleep, human?",
      "Take your time. I have literally eternity.",
    ],
    GameEvent.capture: [
      "Nom nom nom.",
      "Thanks, I was getting hungry.",
      "A fair trade. For me.",
      "Oops, did you need that piece?",
    ],
  };

  /// Returns a random sarcastic string based on the current game event.
  String getRoast(GameEvent event) {
    final list = _roasts[event];
    if (list == null || list.isEmpty) {
      return "I have no words for what just happened.";
    }
    return list[_random.nextInt(list.length)];
  }
}
