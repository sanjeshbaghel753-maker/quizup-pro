import 'package:flutter/material.dart';
import '../../core/services/leaderboard_service.dart';

class LeaderboardScreen extends StatelessWidget {
  LeaderboardScreen({super.key});

  final LeaderboardService service = LeaderboardService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leaderboard")),
      body: StreamBuilder(
        stream: service.getLeaderboard(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map;

              return ListTile(
                leading: Text("#${index + 1}"),
                title: Text(data['name']),
                trailing: Text("${data['score']}"),
              );
            },
          );
        },
      ),
    );
  }
}