import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PlayerListPage extends StatelessWidget {
  final String matchId;

  const PlayerListPage({Key? key, required this.matchId}) : super(key: key);

  Future<Map<String, List<Map<String, dynamic>>>> _fetchPlayers() async {
    final matchDoc = FirebaseFirestore.instance.collection('cricketMatches').doc(matchId);
    final teamsSnapshot = await matchDoc.collection('teams').get();

    Map<String, List<Map<String, dynamic>>> teams = {};

    for (var teamDoc in teamsSnapshot.docs) {
      final teamData = teamDoc.data();
      final teamName = teamData['teamName'];
      List<Map<String, dynamic>> players = [
        {
          'name': teamData['player1'],
          'imageUrl': teamData['imageUrl'] ?? '',
        },
        {
          'name': teamData['player2'],
          'imageUrl': teamData['imageUrl'] ?? '',
        },
        {
          'name': teamData['player3'],
          'imageUrl': teamData['imageUrl'] ?? '',
        },
        {
          'name': teamData['player4'],
          'imageUrl': teamData['imageUrl'] ?? '',
        },
        {
          'name': teamData['player5'],
          'imageUrl': teamData['imageUrl'] ?? '',
        },
      ];
      teams[teamName] = players;
    }

    return teams;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Player List"),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
        future: _fetchPlayers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error fetching players'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No players found'));
          } else {
            final teams = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: teams.entries.map((entry) {
                  final teamName = entry.key;
                  final players = entry.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teamName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ...players.map((player) {
                        final name = player['name'];
                        final imageUrl = player['imageUrl'];
                        return ListTile(
                          leading: imageUrl != null && imageUrl.isNotEmpty ? Image.network(imageUrl) : null,
                          title: Text(name, style: TextStyle(fontSize: 18)),
                        );
                      }).toList(),
                      SizedBox(height: 16),
                    ],
                  );
                }).toList(),
              ),
            );
          }
        },
      ),
    );
  }
}
