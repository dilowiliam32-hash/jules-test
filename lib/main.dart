import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const EFootballSimulatorApp());
}

class EFootballSimulatorApp extends StatelessWidget {
  const EFootballSimulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eFootball 2026 Box Draw Simulator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF030712), // Deep dark void background
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFD700), // Gold accent
          brightness: Brightness.dark,
        ),
      ),
      home: const BoxDrawScreen(),
    );
  }
}

// Player Type enum
enum PlayerType { epic, gold, silver }

// Player data model
class Player {
  final String id;
  final String name;
  final int rating;
  final String position;
  final PlayerType type;
  final List<String> skills;
  final String flagEmoji;
  final String club;
  bool isDrawn;

  Player({
    required this.id,
    required this.name,
    required this.rating,
    required this.position,
    required this.type,
    required this.skills,
    required this.flagEmoji,
    required this.club,
    this.isDrawn = false,
  });

  Color get cardColor {
    switch (type) {
      case PlayerType.epic:
        return const Color(0xFFFFD700); // Majestic Gold
      case PlayerType.gold:
        return const Color(0xFFF1C40F); // Gold
      case PlayerType.silver:
        return const Color(0xFFBDC3C7); // Silver
    }
  }

  String get typeLabel {
    switch (type) {
      case PlayerType.epic:
        return "Big Time & Epic";
      case PlayerType.gold:
        return "Trending / Highlight";
      case PlayerType.silver:
        return "Standard";
    }
  }
}

class BoxDrawScreen extends StatefulWidget {
  const BoxDrawScreen({super.key});

  @override
  State<BoxDrawScreen> createState() => _BoxDrawScreenState();
}

class _BoxDrawScreenState extends State<BoxDrawScreen> {
  // Game balances
  int coins = 10000;
  int gp = 13807130;
  int efPoints = 39;

  // Box state
  List<Player> playerPool = [];
  List<Player> drawHistory = [];
  bool isDrawing = false;
  List<Player> recentlyDrawn = [];
  int drawAnimationIndex = 0;
  bool showEpicReveal = false;
  Player? currentEpicPlayer;

  // Search/Filter for View All
  String searchQuery = "";
  String filterType = "All";

  @override
  void initState() {
    super.initState();
    _initializeBox();
  }

  // Initialize/Reset Box with 150 players
  void _initializeBox() {
    setState(() {
      playerPool = [];
      drawHistory = [];
      recentlyDrawn = [];
      showEpicReveal = false;

      // 1. Featured Epic Players (France 1998 Theme)
      playerPool.add(Player(
        id: 'epic_desailly',
        name: 'Marcel Desailly',
        rating: 102,
        position: 'CB',
        type: PlayerType.epic,
        flagEmoji: '🇫🇷',
        club: 'France 1998',
        skills: ['Air Fortress', 'Shadow Dash'],
      ));

      playerPool.add(Player(
        id: 'epic_vieira',
        name: 'Patrick Vieira',
        rating: 101,
        position: 'DMF',
        type: PlayerType.epic,
        flagEmoji: '🇫🇷',
        club: 'France 1998',
        skills: ['Calculated Passes', 'Long Range Intercept'],
      ));

      playerPool.add(Player(
        id: 'epic_thuram',
        name: 'Lilian Thuram',
        rating: 102,
        position: 'RB',
        type: PlayerType.epic,
        flagEmoji: '🇫🇷',
        club: 'France 1998',
        skills: ['Defensive Beacon', 'Long Range Intercept'],
      ));

      // 2. Gold Players (Highlight / Tier 2) - 27 Players
      final goldNames = [
        'K. Benzema', 'H. Lloris', 'O. Giroud', 'P. Pogba', 'N. Kanté',
        'R. Varane', 'L. Hernandez', 'B. Pavard', 'A. Rabiot', 'O. Dembélé',
        'C. Tolisso', 'T. Lemar', 'S. Umtiti', 'A. Martial', 'N. Fekir',
        'K. Coman', 'M. Sissoko', 'A. Areola', 'S. Mandanda', 'L. Digne',
        'K. Zouma', 'P. Kimpembe', 'W. Ben Yedder', 'J. Ikone', 'C. Lenglet',
        'M. Guendouzi', 'L. Dubois'
      ];
      final goldPositions = ['CF', 'GK', 'CF', 'CMF', 'DMF', 'CB', 'LB', 'RB', 'CMF', 'RWF', 'CMF', 'LMF', 'CB', 'CF', 'AMF', 'LWF', 'CMF', 'GK', 'GK', 'LB', 'CB', 'CB', 'CF', 'RWF', 'CB', 'CMF', 'RB'];

      for (int i = 0; i < goldNames.length; i++) {
        playerPool.add(Player(
          id: 'gold_$i',
          name: goldNames[i],
          rating: 85 + (i % 6), // 85-90 ratings
          position: goldPositions[i],
          type: PlayerType.gold,
          flagEmoji: '🇫🇷',
          club: 'Ligue 1',
          skills: ['Double Touch', 'Interception'],
        ));
      }

      // 3. Silver Players (Standard Tier 3) - 120 Players
      final firstNames = ['Jean', 'Pierre', 'Louis', 'Lucas', 'Marc', 'Antoine', 'Guillaume', 'Nicolas', 'Julien', 'Thomas'];
      final lastNames = ['Martin', 'Bernard', 'Dubois', 'Thomas', 'Robert', 'Richard', 'Petit', 'Durand', 'Leroy', 'Moreau'];
      final positionsList = ['CF', 'LWF', 'RWF', 'AMF', 'CMF', 'DMF', 'LB', 'CB', 'RB', 'GK'];
      final countries = ['🇫🇷', '🇩🇪', '🏴󠁧󠁢󠁥󠁮󠁧󠁿', '🇮🇹', '🇪🇸', '🇧🇷', '🇦🇷', '🇳🇱', '🇧🇪', '🇵🇹'];

      final rand = Random();
      for (int i = 0; i < 120; i++) {
        final fName = firstNames[rand.nextInt(firstNames.length)];
        final lName = lastNames[rand.nextInt(lastNames.length)];
        final pos = positionsList[rand.nextInt(positionsList.length)];
        final flag = countries[rand.nextInt(countries.length)];
        final rating = 70 + rand.nextInt(12); // 70-81 ratings

        playerPool.add(Player(
          id: 'silver_$i',
          name: '${fName.substring(0, 1)}. $lName',
          rating: rating,
          position: pos,
          type: PlayerType.silver,
          flagEmoji: flag,
          club: 'Global Football',
          skills: ['Fighting Spirit'],
        ));
      }

      // Shuffle pool so drawing feels randomized, but maintaining exact box content guarantee
      playerPool.shuffle();
    });
  }

  // Draw 1 player (costs 100 coins)
  void _drawOne() {
    if (coins < 100) {
      _showErrorSnackBar("Insufficient eFootball Coins!");
      return;
    }

    final remaining = playerPool.where((p) => !p.isDrawn).toList();
    if (remaining.isEmpty) {
      _showErrorSnackBar("The Box is empty! Please Reset Box.");
      return;
    }

    setState(() {
      coins -= 100;
      isDrawing = true;
      recentlyDrawn = [];
    });

    final rand = Random();
    final drawnPlayer = remaining[rand.nextInt(remaining.length)];

    setState(() {
      drawnPlayer.isDrawn = true;
      drawHistory.insert(0, drawnPlayer);
      recentlyDrawn.add(drawnPlayer);
    });

    if (drawnPlayer.type == PlayerType.epic) {
      _triggerEpicReveal(drawnPlayer);
    } else {
      _showNormalReveal();
    }
  }

  // Draw 10 players (costs 900 coins)
  void _drawTen() {
    if (coins < 900) {
      _showErrorSnackBar("Insufficient eFootball Coins!");
      return;
    }

    final remaining = playerPool.where((p) => !p.isDrawn).toList();
    if (remaining.isEmpty) {
      _showErrorSnackBar("The Box is empty! Please Reset Box.");
      return;
    }

    setState(() {
      coins -= 900;
      isDrawing = true;
      recentlyDrawn = [];
    });

    final rand = Random();
    final List<Player> pulled = [];
    final countToDraw = min(10, remaining.length);

    // Random selection from remaining players
    final tempRemaining = List<Player>.from(remaining);
    for (int i = 0; i < countToDraw; i++) {
      final index = rand.nextInt(tempRemaining.length);
      final p = tempRemaining.removeAt(index);
      p.isDrawn = true;
      pulled.add(p);
      drawHistory.insert(0, p);
    }

    setState(() {
      recentlyDrawn = pulled;
    });

    // Check if any Epic was drawn in the batch
    final epicPulled = pulled.firstWhere(
      (p) => p.type == PlayerType.epic,
      orElse: () => Player(id: '', name: '', rating: 0, position: '', type: PlayerType.silver, flagEmoji: '', club: '', skills: []),
    );

    if (epicPulled.id.isNotEmpty) {
      _triggerEpicReveal(epicPulled);
    } else {
      _showNormalReveal();
    }
  }

  void _triggerEpicReveal(Player player) {
    setState(() {
      currentEpicPlayer = player;
      showEpicReveal = true;
    });
  }

  void _showNormalReveal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(20),
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars, color: Colors.amber, size: 60),
                const SizedBox(height: 10),
                const Text(
                  'BOX DRAW RESULT',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: Colors.amber,
                  ),
                ),
                const Divider(color: Colors.amber, thickness: 1),
                const SizedBox(height: 15),
                SizedBox(
                  height: min(280, recentlyDrawn.length * 56.0 + 20),
                  child: ListView.builder(
                    itemCount: recentlyDrawn.length,
                    itemBuilder: (context, index) {
                      final p = recentlyDrawn[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: p.type == PlayerType.epic
                              ? Colors.amber.withOpacity(0.15)
                              : (p.type == PlayerType.gold ? Colors.yellow.withOpacity(0.08) : Colors.white10),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: p.type == PlayerType.epic ? Colors.amber : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(p.flagEmoji, style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.type == PlayerType.epic ? Colors.amber : Colors.white24,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                p.position,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                p.name,
                                style: TextStyle(
                                  fontWeight: p.type == PlayerType.epic ? FontWeight.bold : FontWeight.normal,
                                  color: p.type == PlayerType.epic ? Colors.amber : Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${p.rating}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      isDrawing = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _addCoins() {
    setState(() {
      coins += 2000;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('+2,000 eFootball Coins Added!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // Modal to show all 150 players (remaining and drawn)
  void _showViewAllDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredList = playerPool.where((p) {
              final matchesSearch = p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                  p.position.toLowerCase().contains(searchQuery.toLowerCase());

              if (filterType == "Remaining") {
                return matchesSearch && !p.isDrawn;
              } else if (filterType == "Drawn") {
                return matchesSearch && p.isDrawn;
              } else if (filterType == "Epic") {
                return matchesSearch && p.type == PlayerType.epic;
              }
              return matchesSearch;
            }).toList();

            // Sort so Epics are at top
            filteredList.sort((a, b) {
              if (a.type == PlayerType.epic && b.type != PlayerType.epic) return -1;
              if (a.type != PlayerType.epic && b.type == PlayerType.epic) return 1;
              return b.rating.compareTo(a.rating);
            });

            return DraggableScrollableSheet(
              initialChildSize: 0.8,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'BOX CONTENTS (150 PLAYERS TOTAL)',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.amber),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Search player or position...',
                          prefixIcon: const Icon(Icons.search, color: Colors.white54),
                          filled: true,
                          fillColor: Colors.white10,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: ['All', 'Remaining', 'Drawn', 'Epic'].map((type) {
                          final isSelected = filterType == type;
                          return ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            onSelected: (selected) {
                              setModalState(() {
                                filterType = type;
                              });
                            },
                            selectedColor: Colors.amber,
                            backgroundColor: Colors.white10,
                            labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            final p = filteredList[index];
                            return Opacity(
                              opacity: p.isDrawn ? 0.4 : 1.0,
                              child: Card(
                                color: p.isDrawn ? Colors.black38 : const Color(0xFF1E293B),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: p.cardColor.withOpacity(0.2),
                                    child: Text(
                                      '${p.rating}',
                                      style: TextStyle(color: p.cardColor, fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Text(p.flagEmoji),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          p.name,
                                          style: TextStyle(
                                            fontWeight: p.type == PlayerType.epic ? FontWeight.bold : FontWeight.normal,
                                            color: p.type == PlayerType.epic ? Colors.amber : Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Text('${p.position} • ${p.club} • ${p.typeLabel}', style: const TextStyle(color: Colors.white54)),
                                  trailing: p.isDrawn
                                      ? const Icon(Icons.check_circle, color: Colors.greenAccent)
                                      : Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                                          child: const Text('AVAILABLE', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // Modal to show Product Details
  void _showProductDetailsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('PRODUCT DETAILS', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Box Draw Rules:',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                '• The draw pool consists of exactly 150 players.\n'
                '• Every single player in the box is unique.\n'
                '• Once a player is drawn, they are removed from the box completely.\n'
                '• This guarantees that within 150 draws, you will successfully obtain all 3 featured Epic players (100% Guaranteed).\n'
                '• Probability updates in real-time as the box depletes.',
                style: TextStyle(height: 1.4),
              ),
              SizedBox(height: 15),
              Text(
                'Odds at Initial State (150/150):',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                '• Epic Players (3): 2.0%\n'
                '• Gold Highlights (27): 18.0%\n'
                '• Silver Standard (120): 80.0%',
                style: TextStyle(height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CLOSE', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int drawnCount = playerPool.where((p) => p.isDrawn).length;
    final int remainingCount = 150 - drawnCount;

    return Scaffold(
      body: Stack(
        children: [
          // Main Body Scrollable View
          SafeArea(
            child: Column(
              children: [
                // 1. HEADER BAR (replicates eFootball balance indicators)
                _buildHeaderBar(),

                // 2. MAIN SIMULATOR SCROLL BODY
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Showcase Banner
                        _buildEpicBanner(remainingCount),

                        const SizedBox(height: 15),

                        // Featured Players Grid
                        _buildFeaturedPlayersGrid(),

                        const SizedBox(height: 20),

                        // Main Draw & Reset Action Buttons
                        _buildActionSection(remainingCount),

                        const SizedBox(height: 15),

                        // Draw history log
                        _buildDrawHistorySection(),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. EPIC REVEAL OVERLAY (Fullscreen cinematic glow animation)
          if (showEpicReveal && currentEpicPlayer != null)
            _buildEpicRevealOverlay(),
        ],
      ),
    );
  }

  // Replicates eFootball top panel with GP, Points, Coins, etc.
  Widget _buildHeaderBar() {
    return Container(
      color: const Color(0xFF0B0F19),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: eFootball Points & GP
          Row(
            children: [
              // Points
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.amber,
                      child: Text('e', style: TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 5),
                    Text('$efPoints', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // GP
              Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    gp.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} '),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),

          // Center: eFootball Logo Style
          const Text(
            'eFootball™ 2026',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Colors.yellowAccent,
            ),
          ),

          // Right: Coins balance + Quick Add
          Row(
            children: [
              GestureDetector(
                onTap: _addCoins,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add_circle, color: Colors.blueAccent, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        coins.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.copyright, color: Colors.amber, size: 14), // Coins icon
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.info_outline, color: Colors.white60, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  // Epic display Banner
  Widget _buildEpicBanner(int remainingCount) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.yellow.withOpacity(0.3), width: 1.5),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF030712)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // Title Banner
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.yellow.withOpacity(0.15),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.star, color: Colors.yellow, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'BIG TIME & EPIC: FRANCE 1998',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.yellow, letterSpacing: 1),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'SPECIAL DRAW',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // User reference image display with fallbacks
          Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                'assets/images/france_1998_banner.jpg',
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback beautiful graphic design when assets are offline
                  return Container(
                    height: 180,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.sports_soccer, size: 50, color: Colors.amber),
                          SizedBox(height: 10),
                          Text(
                            'FRANCE 1998 SQUAD',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 3),
                          ),
                          Text(
                            'Marcel Desailly • Patrick Vieira • Lilian Thuram',
                            style: TextStyle(fontSize: 12, color: Colors.amber),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              // Position absolute label for remaining
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.greenAccent, width: 1),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'BOX LIMIT',
                        style: TextStyle(fontSize: 8, color: Colors.white54, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '$remainingCount / 150',
                        style: const TextStyle(fontSize: 16, color: Colors.greenAccent, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Epic display grid
  Widget _buildFeaturedPlayersGrid() {
    // Get the three epics
    final epics = playerPool.where((p) => p.type == PlayerType.epic).toList();
    if (epics.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FEATURED EPIC PLAYERS',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.amber),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: epics.map((player) => _buildEpicCard(player)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEpicCard(Player player) {
    return Container(
      width: 105,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: player.isDrawn
              ? [Colors.black54, Colors.black87]
              : [const Color(0xFF2C1B18), const Color(0xFF1F110E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(
          color: player.isDrawn ? Colors.white10 : Colors.amber,
          width: player.isDrawn ? 1 : 2,
        ),
        boxShadow: player.isDrawn
            ? []
            : [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.15),
                  blurRadius: 8,
                  spreadRadius: 2,
                )
              ],
      ),
      child: Column(
        children: [
          // Top metadata
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  player.position,
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
              Text(player.flagEmoji, style: const TextStyle(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),

          // Rating
          Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shield,
                size: 45,
                color: player.isDrawn ? Colors.white24 : Colors.amber,
              ),
              Text(
                '${player.rating}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Name
          Text(
            player.name.split(' ').last,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: player.isDrawn ? Colors.white30 : Colors.amber,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),

          // Mini stars
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => Icon(
                Icons.star,
                size: 8,
                color: player.isDrawn ? Colors.white10 : Colors.amber,
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Status indicator
          Text(
            player.isDrawn ? 'DRAWN' : 'IN BOX',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: player.isDrawn ? Colors.redAccent : Colors.greenAccent,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom action triggers
  Widget _buildActionSection(int remainingCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          // Coins cost & Balance row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                  const SizedBox(width: 6),
                  Text(
                    'Available In Box: $remainingCount / 150',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _showProductDetailsDialog,
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.blueAccent, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Product Details',
                      style: TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Draw Buttons
          Row(
            children: [
              // x1 Draw
              Expanded(
                child: ElevatedButton(
                  onPressed: isDrawing ? null : _drawOne,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.white10),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person, size: 16),
                          SizedBox(width: 4),
                          Text('Draw x1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.copyright, color: Colors.amber, size: 12),
                          const SizedBox(width: 4),
                          Text('100', style: TextStyle(color: Colors.yellowAccent.shade700, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // x10 Draw
              Expanded(
                child: ElevatedButton(
                  onPressed: isDrawing ? null : _drawTen,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade700,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.group, size: 16),
                          SizedBox(width: 4),
                          Text('Draw x10', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.copyright, color: Colors.black, size: 12),
                          SizedBox(width: 4),
                          Text('900', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Reset & View All row
          Row(
            children: [
              // View All
              Expanded(
                child: OutlinedButton(
                  onPressed: _showViewAllDialog,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.amber, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('View All Players', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),

              // Reset Box
              Expanded(
                child: OutlinedButton(
                  onPressed: _initializeBox,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Reset Box', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Draw history list
  Widget _buildDrawHistorySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RECENT DRAWS HISTORY',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white70),
          ),
          const SizedBox(height: 10),
          if (drawHistory.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
              child: const Center(
                child: Text('No draws made yet. Start your box draw!', style: TextStyle(color: Colors.white30)),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: min(5, drawHistory.length),
              itemBuilder: (context, index) {
                final p = drawHistory[index];
                return Card(
                  color: p.type == PlayerType.epic ? const Color(0xFF2E1B18) : Colors.white10,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: p.cardColor.withOpacity(0.2),
                      child: Text('${p.rating}', style: TextStyle(color: p.cardColor, fontWeight: FontWeight.bold)),
                    ),
                    title: Row(
                      children: [
                        Text(p.flagEmoji),
                        const SizedBox(width: 8),
                        Text(p.name, style: TextStyle(fontWeight: p.type == PlayerType.epic ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                    subtitle: Text('${p.position} • ${p.typeLabel}'),
                    trailing: Icon(
                      Icons.star,
                      color: p.type == PlayerType.epic ? Colors.amber : Colors.transparent,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // Cinematic Fullscreen Epic reveal overlay
  Widget _buildEpicRevealOverlay() {
    final player = currentEpicPlayer!;
    return Container(
      color: Colors.black.withOpacity(0.95),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Shimmering Golden Stars
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.yellowAccent, size: 30),
                  Icon(Icons.star, color: Colors.yellowAccent, size: 40),
                  Icon(Icons.star, color: Colors.yellowAccent, size: 30),
                ],
              ),
              const SizedBox(height: 15),

              const Text(
                'E P I C   P U L L !',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.amber,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(color: Colors.yellowAccent, blurRadius: 15),
                  ],
                ),
              ),
              const SizedBox(height: 5),

              const Text(
                'FRANCE 1998 LEGEND',
                style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 2),
              ),

              const SizedBox(height: 30),

              // Majestic Player Card Showcase
              Container(
                width: 260,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B1E12), Color(0xFF1E0F0A), Color(0xFF0F0705)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: Colors.amber, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.yellowAccent.withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Header inside card
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            player.position,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 14),
                          ),
                        ),
                        Text(player.flagEmoji, style: const TextStyle(fontSize: 24)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Rating Badge
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.shield, size: 90, color: Colors.amber),
                        Text(
                          '${player.rating}',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Player Name
                    Text(
                      player.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.amber),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      player.club,
                      style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 15),

                    // Star details
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (index) => const Icon(Icons.star, color: Colors.amber, size: 16),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Signature Skills display
                    const Text('SPECIAL SKILLS', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: Colors.white38)),
                    const SizedBox(height: 6),
                    Column(
                      children: player.skills.map((skill) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Text(
                            skill,
                            style: const TextStyle(color: Colors.yellowAccent, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Tap to continue Button
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    showEpicReveal = false;
                    isDrawing = false;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'TAP TO CONTINUE',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
