import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models/game_card.dart';
import '../../models/game_state.dart';
import '../../services/database_service.dart';

class GameScreen extends StatefulWidget {
  final String mode;
  final int playerCount;
  final String difficulty;
  final String? roomCode;

  const GameScreen({
    super.key,
    required this.mode,
    required this.playerCount,
    required this.difficulty,
    this.roomCode,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameState _gameState;
  final DatabaseService _dbService = DatabaseService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _myUid = FirebaseAuth.instance.currentUser?.uid ?? 'player_0';
  bool _isSavingResult = false;
  bool _isInitialized = false;
  final List<String> _selectedStackIds = [];
  late AnimationController _timerController;
  final Map<String, GlobalKey> _playerKeys = {};
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _hasVibratedThisTurn = false;

  GameCard? _animCard;
  GameCard? _animCardHiding;
  Offset _animPos = Offset.zero;
  bool _isAnimVisible = false;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(() {
      // Vibration si reste moins de 2 secondes (80% du temps écoulé)
      if (_timerController.value > 0.8 && !_hasVibratedThisTurn) {
        int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
        if (_gameState.currentPlayerIndex == (myIndex == -1 ? 0 : myIndex)) {
          _vibrateWarning();
        }
      }
    })..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _autoPlayCurrentPlayer();
      }
    });

    if (widget.mode != 'friend') {
      _gameState = GameState();
      _gameState.initializeGame(widget.playerCount, widget.difficulty);
      _isInitialized = true;
      _timerController.forward();
    }
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  void _autoPlayCurrentPlayer() {
    if (!mounted) return;
    int currentIndex = _gameState.currentPlayerIndex;
    var currentPlayer = _gameState.players[currentIndex];
    if (currentPlayer.hand.isNotEmpty) {
      _handleHandCardTap(currentPlayer.hand[0]);
    }
  }

  void _toggleStackSelection(String stackId) {
    setState(() {
      if (_selectedStackIds.contains(stackId)) {
        _selectedStackIds.remove(stackId);
      } else {
        _selectedStackIds.add(stackId);
      }
    });
  }

  void _vibrateWarning() async {
    if (await Vibration.hasVibrator() ?? false) {
      // Vibration en deux coups : attend 0ms, vibre 200ms, pause 100ms, vibre 200ms
      Vibration.vibrate(pattern: [0, 200, 100, 200]);
      _hasVibratedThisTurn = true;
    }
  }

  void _playSound(String fileName) {
    // Par défaut audioplayers cherche dans 'assets/'.
    // Comme vos sons sont dans un dossier 'sounds' à la racine, on vide le préfixe.
    _audioPlayer.audioCache.prefix = '';
    _audioPlayer.play(AssetSource(fileName));
  }

  void _showError(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.redAccent,
      textColor: Colors.white,
    );
    _playSound('sounds/error.wav');
  }

  void _handleTableDrop(GameCard card) {
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;
    if (_gameState.currentPlayerIndex != myIndex) return;

    setState(() {
      _gameState.playCard(_gameState.players[myIndex], card);
      _playSound('sounds/card_slide.wav');
    });
    _afterMove();
  }

  void _handleStackDrop(GameCard card, String stackId) {
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;
    if (_gameState.currentPlayerIndex != myIndex) return;

    setState(() {
      bool success = _gameState.addToStack(_gameState.players[myIndex], card, stackId);
      if (success) {
        _playSound('sounds/card_place.wav');
        _selectedStackIds.clear();
      } else {
        _showError("Action impossible (Max 18)");
      }
    });
    _afterMove();
  }

  void _afterMove() {
    _timerController.reset();
    _hasVibratedThisTurn = false;
    if (!_gameState.isGameOver) {
      _timerController.forward();
    }
    if (widget.mode == 'friend' && widget.roomCode != null) {
      _updateFirestoreState();
    } else {
      if (_gameState.isGameOver) {
        _finishGame();
      } else {
        _checkAITurn();
      }
    }
  }

  Future<void> _updateFirestoreState() async {
    await _db.collection('rooms').doc(widget.roomCode).update({'gameState': _gameState.toMap()});
  }

  void _checkAITurn() {
    if (widget.mode == 'friend') return;
    if (_gameState.players[_gameState.currentPlayerIndex].isAI && !_gameState.isGameOver) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        final aiPlayer = _gameState.players[_gameState.currentPlayerIndex];
        if (aiPlayer.hand.isNotEmpty) {
          final card = aiPlayer.hand[0];
          
          double sw = MediaQuery.of(context).size.width;
          Offset start = Offset(sw/2 - 22, 40); 
          
          final key = _playerKeys[aiPlayer.id];
          if (key != null && key.currentContext != null) {
            final RenderBox box = key.currentContext!.findRenderObject() as RenderBox;
            final Offset pos = box.localToGlobal(Offset.zero);
            final double topPadding = MediaQuery.of(context).padding.top;
            // On centre le départ sur l'avatar/fan de l'IA
            start = Offset(pos.dx + (box.size.width / 2) - 22, pos.dy - topPadding);
          }
          
          bool captures = _gameState.tableStacks.any((s) => s.cards.last.number == card.number);
          double sh = MediaQuery.of(context).size.height;
          Offset end = captures ? Offset(sw/2 - 22, sh/2 - 80) : Offset(sw/2 + 40, sh/2 + 40);

          _animateMove(card, start, end, () {
            setState(() => _gameState.playCard(aiPlayer, card));
            _afterMove();
          }, isCapture: captures, isPlayer: false);
        }
      });
    }
  }

  void _animateMove(GameCard card, Offset start, Offset end, VoidCallback onComplete, {bool isCapture = false, bool isPlayer = true}) {
    setState(() {
      _animCard = card;
      _animCardHiding = isPlayer ? card : null; // Cache la carte dans la main du joueur
      _animPos = start;
      _isAnimVisible = true;
    });
    
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) setState(() => _animPos = end);
    });

    if (isCapture) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          double sw = MediaQuery.of(context).size.width;
          double sh = MediaQuery.of(context).size.height;
          // Position de la pile "CAPTURER"
          Offset capPos = isPlayer ? Offset(30, sh - 100) : Offset(20, sh / 2);
          setState(() => _animPos = capPos);
        }
      });
      Future.delayed(const Duration(milliseconds: 1100), () {
        if (mounted) {
          setState(() {
            _isAnimVisible = false;
            _animCardHiding = null;
          });
          onComplete();
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 550), () {
        if (mounted) {
          setState(() {
            _isAnimVisible = false;
            _animCardHiding = null;
          });
          onComplete();
        }
      });
    }
  }

  Future<void> _finishGame() async {
    if (_isSavingResult) return;
    setState(() => _isSavingResult = true);
    GamePlayer winner = _gameState.players.reduce((a, b) => a.score > b.score ? a : b);
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;
    bool isWinner = winner.id == _gameState.players[myIndex].id;
    try {
      await _dbService.saveGameResult(score: _gameState.players[myIndex].score, isWin: isWinner, mode: widget.mode, playerCount: widget.playerCount);
    } catch (e) { debugPrint("Error: $e"); }
    if (mounted) _showGameOverDialog(winner, isWinner);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode == 'friend' && widget.roomCode != null) {
      return StreamBuilder<DocumentSnapshot>(
        stream: _db.collection('rooms').doc(widget.roomCode).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            if (data['gameState'] != null) {
              _gameState = GameState.fromMap(data['gameState']);
              _isInitialized = true;
            }
          }
          return !_isInitialized ? _buildLoading() : _buildGameUI();
        },
      );
    }
    return _buildGameUI();
  }

  Widget _buildLoading() => const Scaffold(backgroundColor: Color(0xFF072412), body: Center(child: CircularProgressIndicator(color: Color(0xFFC5A358))));

  Widget _buildGameUI() {
    return Scaffold(
      backgroundColor: const Color(0xFF05190D),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildTapisOvale(),
                      _buildOpponentsLayer(),
                      _buildTableCards(),
                      _buildPilesInfo(),
                    ],
                  ),
                ),
                _buildPlayerSection(),
              ],
            ),
            if (_isAnimVisible && _animCard != null)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                left: _animPos.dx,
                top: _animPos.dy,
                child: IgnorePointer(child: _buildSingleCardUI(_animCard!)),
              ),
            if (_isSavingResult) const Center(child: CircularProgressIndicator(color: Color(0xFFC5A358))),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.pause_circle_filled, color: Color(0xFFC5A358), size: 36), onPressed: _showPauseMenu),
          _buildGoldCounter(),
          _buildScoreBoard(),
        ],
      ),
    );
  }

  Widget _buildGoldCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
      child: const Row(
        children: [
          Icon(Icons.stars, color: Color(0xFFFFD700), size: 18),
          SizedBox(width: 6),
          Text("120", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildTapisOvale() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.95,
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: BoxDecoration(
        color: const Color(0xFF072412),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: const Color(0xFFC5A358), width: 3),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, spreadRadius: 5),
        ],
        image: const DecorationImage(
          image: AssetImage('images/fonds.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildOpponentsLayer() {
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;

    List<GamePlayer> opponents = [];
    for (int i = 1; i < _gameState.players.length; i++) {
      opponents.add(_gameState.players[(myIndex + i) % _gameState.players.length]);
    }

    return Stack(
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: opponents.map((opp) {
                _playerKeys[opp.id] ??= GlobalKey();
                return Column(
                  key: _playerKeys[opp.id],
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildCardFan(opp.hand.length),
                    _buildPlayerAvatar(opp),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerAvatar(GamePlayer player, {bool isCurrentPlayer = false}) {
    bool isTurn = _gameState.players[_gameState.currentPlayerIndex].id == player.id;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle, 
            border: Border.all(color: isTurn ? const Color(0xFFC5A358) : Colors.white24, width: 2)
          ),
          child: CircleAvatar(
            radius: isCurrentPlayer ? 28 : 22,
            backgroundColor: isCurrentPlayer ? Colors.blueAccent : Colors.blueGrey,
            child: Text(
              player.name.isNotEmpty ? player.name[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        if (isTurn) 
          Container(
            width: isCurrentPlayer ? 60 : 40,
            height: 4,
            margin: const EdgeInsets.only(top: 4),
            child: AnimatedBuilder(
              animation: _timerController,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: 1.0 - _timerController.value,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC5A358)),
                );
              },
            ),
          ),
        const SizedBox(height: 4),
        Text(
          player.name, 
          style: TextStyle(
            color: isTurn ? Colors.white : Colors.white60, 
            fontSize: 10, 
            fontWeight: FontWeight.bold
          )
        ),
      ],
    );
  }

  Widget _buildCardFan(int count, {bool isVertical = false}) {
    return SizedBox(
      width: isVertical ? 40 : 80,
      height: isVertical ? 80 : 40,
      child: Stack(
        children: List.generate(count.clamp(0, 5), (i) => Positioned(
          left: isVertical ? 0 : i * 10.0,
          top: isVertical ? i * 10.0 : 0,
          child: Image.asset('images/carte.png', width: 30, height: 42),
        )),
      ),
    );
  }

  Widget _buildTableCards() {
    return DragTarget<GameCard>(
      onAcceptWithDetails: (details) => _handleTableDrop(details.data),
      builder: (context, _, __) => Center(
        child: Container(
          width: 240,
          alignment: Alignment.center,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: _gameState.tableStacks.map((stack) => _buildStackWidget(stack)).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPilesInfo() {
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;
    return Positioned(
      bottom: 10,
      left: 25, right: 25,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildPileAsset("CAPTURER", "${_gameState.players[myIndex].capturedCards.length}"),
          _buildPileAsset("PIOCHE", "${_gameState.deck.length}", sub: "M${_gameState.currentManche}"),
        ],
      ),
    );
  }

  Widget _buildPileAsset(String label, String count, {String? sub}) {
    return Column(
      children: [
        Stack(alignment: Alignment.center, children: [
          Image.asset('images/carte.png', width: 45, height: 60, opacity: const AlwaysStoppedAnimation(0.8)),
          Text(count, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.bold)),
        if (sub != null) Text(sub, style: const TextStyle(color: Color(0xFFC5A358), fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPlayerSection() {
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;
    var player = _gameState.players[myIndex];
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: player.hand.map((card) {
            bool isHiding = _animCardHiding == card;
            return Builder(
              builder: (cardContext) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Opacity(
                  opacity: isHiding ? 0.0 : 1.0,
                  child: Draggable<GameCard>(
                    data: card,
                    feedback: Material(color: Colors.transparent, child: _buildSingleCardUI(card)),
                    childWhenDragging: Opacity(opacity: 0.2, child: _buildSingleCardUI(card)),
                    child: GestureDetector(
                      onTap: () {
                        if (isHiding) return;
                        final RenderBox box = cardContext.findRenderObject() as RenderBox;
                        final Offset pos = box.localToGlobal(Offset.zero);
                        final double topPadding = MediaQuery.of(context).padding.top;
                        _handleHandCardTap(card, startPos: Offset(pos.dx, pos.dy - topPadding));
                      },
                      child: _buildSingleCardUI(card),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        _buildPlayerAvatar(player, isCurrentPlayer: true),
        const SizedBox(height: 10),
      ],
    );
  }

  void _handleHandCardTap(GameCard card, {Offset? startPos}) {
    int myIndex = _gameState.players.indexWhere((p) => p.id == _myUid);
    if (myIndex == -1) myIndex = 0;
    if (_gameState.currentPlayerIndex != myIndex) return;

    double sw = MediaQuery.of(context).size.width;
    double sh = MediaQuery.of(context).size.height;
    
    bool captures = _gameState.tableStacks.any((s) => s.cards.last.number == card.number) || _selectedStackIds.isNotEmpty;
    
    Offset start = startPos ?? Offset(sw/2 - 22, sh - 150);
    Offset end = captures ? Offset(sw/2 - 22, sh/2 - 80) : Offset(sw/2 + 40, sh/2 + 40);

    _animateMove(card, start, end, () {
      setState(() {
        if (_selectedStackIds.isNotEmpty) {
          _gameState.playCard(_gameState.players[myIndex], card, selectedStackIds: _selectedStackIds);
          _selectedStackIds.clear();
          _playSound('sounds/capture.wav');
        } else {
          _gameState.playCard(_gameState.players[myIndex], card);
          _playSound('sounds/card_slide.wav');
        }
      });
      _afterMove();
    }, isCapture: captures, isPlayer: true);
  }

  Widget _buildSingleCardUI(GameCard card) {
    return Container(
      width: 45, height: 65,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2)]),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("${card.number}", style: TextStyle(color: card.color, fontWeight: FontWeight.bold, fontSize: 16)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(card.points, (index) => Icon(Icons.star, size: 8, color: card.color))),
        ],
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Scores", style: TextStyle(color: Color(0xFFC5A358), fontSize: 10, fontWeight: FontWeight.bold)),
          ..._gameState.players.map((p) => Row(children: [
            CircleAvatar(radius: 3, backgroundColor: p.isAI ? Colors.red : Colors.blue),
            const SizedBox(width: 5),
            Text("${p.name.isNotEmpty ? p.name[0] : '?'} ${p.score}", style: const TextStyle(color: Colors.white, fontSize: 10)),
          ])),
        ],
      ),
    );
  }

  void _showPauseMenu() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Pause",
      barrierColor: Colors.black87,
      pageBuilder: (context, _, __) {
        return Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF072412),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC5A358), width: 2),
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("PAUSE", style: TextStyle(color: Color(0xFFC5A358), fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC5A358), foregroundColor: Colors.black),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("REPRENDRE"),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () { Navigator.pop(context); Navigator.pop(context); },
                    child: const Text("QUITTER", style: TextStyle(color: Colors.white70)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showGameOverDialog(GamePlayer winner, bool isWinner) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "GameOver",
      barrierColor: Colors.black.withOpacity(0.9),
      pageBuilder: (context, _, __) {
        return Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF072412),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC5A358), width: 2),
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(isWinner ? "VICTOIRE !" : "DÉFAITE", style: const TextStyle(color: Color(0xFFC5A358), fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Text("${winner.name} a gagné !", style: const TextStyle(color: Colors.white, fontSize: 18)),
                  const SizedBox(height: 10),
                  ..._gameState.players.map((p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.name, style: const TextStyle(color: Colors.white70)),
                        Text("${p.score} pts", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC5A358), foregroundColor: Colors.black),
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        _isSavingResult = false;
                        _gameState = GameState();
                        _gameState.initializeGame(widget.playerCount, widget.difficulty);
                        _timerController.reset();
                        _timerController.forward();
                      });
                    },
                    child: const Text("REJOUER"),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStackWidget(CardStack stack) {
    bool isSelected = _selectedStackIds.contains(stack.id);
    int weight = stack.cards.fold(0, (sum, c) => sum + c.number);
    return DragTarget<GameCard>(
      onAcceptWithDetails: (details) => _handleStackDrop(details.data, stack.id),
      builder: (context, _, __) => GestureDetector(
        onTap: () => _toggleStackSelection(stack.id),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: isSelected ? const Color(0xFFC5A358) : Colors.transparent, width: 2), 
                borderRadius: BorderRadius.circular(8)
              ),
              child: _buildSingleCardUI(stack.cards.last),
            ),
            Positioned(
              right: -4, top: -4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(color: Color(0xFFC5A358), shape: BoxShape.circle),
                child: Text("$weight", style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}