import 'package:flutter/material.dart';
import '../database/leaderboard_db.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final LeaderboardDB _db = LeaderboardDB(); // Use singleton instance

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with title and exit button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Leaderboard',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    iconSize: 32,
                    color: Colors.red,
                  ),
                ],
              ),
            ),

            // Leaderboard content
            Expanded(
              child: FutureBuilder<List<LeaderboardEntry>>(
                future: _db.getTopScores(limit: 15),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, size: 48, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading leaderboard',
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${snapshot.error}',
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  final users = snapshot.data ?? [];

                  if (users.isEmpty) {
                    return const Center(
                      child: Text(
                        'No scores yet!\nPlay the game to get started.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        // Top 3 users section
                        if (users.length >= 3)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // 2nd place
                                Expanded(
                                  child: TopUserCard(
                                    user: users[1],
                                    color: const Color(0xFFB0C4DE),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // 1st place (taller)
                                Expanded(
                                  child: TopUserCard(
                                    user: users[0],
                                    color: const Color(0xFFFFD700),
                                    isFirst: true,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // 3rd place
                                Expanded(
                                  child: TopUserCard(
                                    user: users[2],
                                    color: const Color(0xFFCD7F32),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Show top 1-2 if less than 3 scores
                        if (users.length < 3 && users.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: users.map((user) {
                                Color color = const Color(0xFFFFD700);
                                if (user.rank == 2) color = const Color(0xFFB0C4DE);
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: TopUserCard(
                                      user: user,
                                      color: color,
                                      isFirst: user.rank == 1,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                        // List of users 4-15
                        Expanded(
                          child: ListView.builder(
                            itemCount: users.length > 3 ? users.length - 3 : 0,
                            itemBuilder: (context, index) {
                              return UserListItem(user: users[index + 3]);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TopUserCard extends StatelessWidget {
  final LeaderboardEntry user;
  final Color color;
  final bool isFirst;

  const TopUserCard({
    super.key,
    required this.user,
    required this.color,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: EdgeInsets.all(isFirst ? 12 : 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#${user.rank}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isFirst ? 20 : 16,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: isFirst ? 80 : 64,
            height: isFirst ? 80 : 64,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              size: isFirst ? 48 : 36,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isFirst ? 16 : 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${user.score} pts',
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: isFirst ? 14 : 12,
            ),
          ),
        ],
      ),
    );
  }
}

class UserListItem extends StatelessWidget {
  final LeaderboardEntry user;

  const UserListItem({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFECECEC),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              size: 28,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${user.score} pts',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '#${user.rank}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
