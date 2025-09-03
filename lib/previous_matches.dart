import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PreviousMatches extends StatelessWidget {
  Future<List<Map<String, dynamic>>> _fetchPreviousMatches() async {
    final matchesSnapshot = await FirebaseFirestore.instance.collection('matches').get();
    final cricketMatchesCollection = FirebaseFirestore.instance.collection('cricketMatches');

    return await Future.wait(matchesSnapshot.docs.map((doc) async {
      final data = doc.data();
      final matchId = doc.id;

      final teamADoc = await cricketMatchesCollection
          .doc(matchId)
          .collection('teams')
          .doc('teamA')
          .get();
      final teamBDoc = await cricketMatchesCollection
          .doc(matchId)
          .collection('teams')
          .doc('teamB')
          .get();

      return {
        'matchId': matchId,
        'teamAName': teamADoc.data()?['teamName'] ?? 'Unknown Team A',
        'teamBName': teamBDoc.data()?['teamName'] ?? 'Unknown Team B',
        'teamAImageUrl': teamADoc.data()?['imageUrl'] ?? '',
        'teamBImageUrl': teamBDoc.data()?['imageUrl'] ?? '',
        'totalScore': data['totalScore']?.toString() ?? '0',
        'totalWickets': data['totalWickets']?.toString() ?? '0',
      };
    }).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Previous Matches"),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchPreviousMatches(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error fetching previous matches'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No previous matches found'));
          } else {
            final matches = snapshot.data!;

            return ListView.builder(
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final match = matches[index];
                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    leading: match['teamAImageUrl'].isNotEmpty
                        ? Image.network(match['teamAImageUrl'])
                        : null,
                    title: Text("${match['teamAName']} vs ${match['teamBName']}"),
                    subtitle: Text("Score: ${match['totalScore']}/${match['totalWickets']}"),
                    trailing: match['teamBImageUrl'].isNotEmpty
                        ? Image.network(match['teamBImageUrl'])
                        : null,
                    onTap: () {
                      // Handle match tap, e.g., navigate to match details
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
