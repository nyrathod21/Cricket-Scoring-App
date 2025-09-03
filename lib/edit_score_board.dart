import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cricket_match.dart';
import 'match_summary.dart';
import 'player_list_page.dart'; // Import the new PlayerListPage

class EditScoreBoard extends StatefulWidget {
  final String matchId;

  const EditScoreBoard({Key? key, required this.matchId}) : super(key: key);

  @override
  _EditScoreBoardState createState() => _EditScoreBoardState();
}

class _EditScoreBoardState extends State<EditScoreBoard> {
  int runs = 0;
  int score = 0;
  int wickets = 0;
  bool isBatter1OnStrike = true;
  int currentBatterIndex1 = 0;
  int currentBatterIndex2 = 1;
  List<String> battingOrder = []; // Empty batting order initially
  List<String> bowlingOrder = []; // Empty bowling order initially
  int currentOver = 1;
  int currentBall = 0;
  int currentBowlerIndex = 0;
  double runRate = 0.0;
  bool matchFinished = false;

  void _updateScore(String? newRuns) {
    setState(() {
      runs = int.parse(newRuns!);
      score += runs;

      // Save ball outcome to Firestore
      _saveBallOutcome('run', runs);

      // Increment the ball count
      currentBall++;

      // Check if the over is completed
      if (currentBall == 6) {
        currentBall = 0;
        currentOver++;
        currentBowlerIndex = (currentBowlerIndex + 1) % bowlingOrder.length;
      }

      // Alternate the current batter if the runs scored are odd
      if (runs % 2 != 0) {
        isBatter1OnStrike = !isBatter1OnStrike;
      }

      // Calculate the run rate
      _calculateRunRate();

      // Check if match is finished
      _checkMatchFinished();
    });
  }

  void _updateWickets(String? newWicket) {
    setState(() {
      wickets += 1;

      // Save ball outcome to Firestore
      _saveBallOutcome('wicket', newWicket);

      // Change the current batter
      if (isBatter1OnStrike) {
        currentBatterIndex1 = (currentBatterIndex1 + 1) % battingOrder.length;
      } else {
        currentBatterIndex2 = (currentBatterIndex2 + 1) % battingOrder.length;
      }

      // Update the strike
      isBatter1OnStrike = !isBatter1OnStrike;
      // Increment the ball count
      currentBall++;

      // Check if the over is completed
      if (currentBall == 6) {
        currentBall = 0;
        currentOver++;
        currentBowlerIndex = (currentBowlerIndex + 1) % bowlingOrder.length;
      }

      // Calculate the run rate
      _calculateRunRate();

      // Check if match is finished
      _checkMatchFinished();
    });
  }

  void _updateExtras(String? extra) {
    setState(() {
      score += 1;

      // Save ball outcome to Firestore
      _saveBallOutcome('extra', extra);

      // Extras do not count towards balls faced in an over
      // so we do not increment the ball count here

      // Calculate the run rate
      _calculateRunRate();
    });
  }

  void _calculateRunRate() {
    int totalBalls = (currentOver - 1) * 6 + currentBall;
    if (totalBalls > 0) {
      runRate = score / (totalBalls / 6);
    } else {
      runRate = 0.0;
    }
  }

  void _saveBallOutcome(String type, dynamic outcome) {
    final matchDocRef = FirebaseFirestore.instance.collection('matches').doc(widget.matchId);
    final overDocRef = matchDocRef.collection('ballOutcomes').doc('Over $currentOver');

    // Save the ball outcome
    overDocRef.collection('balls').add({
      'ball': currentBall + 1,
      'type': type,
      'outcome': outcome,
      'batter': isBatter1OnStrike ? battingOrder[currentBatterIndex1] : battingOrder[currentBatterIndex2],
      'bowler': bowlingOrder[currentBowlerIndex],
    });

    // Update individual player stats
    _updatePlayerStats(type, outcome);

    // Update the total score and wickets
    matchDocRef.set({
      'totalScore': score,
      'totalWickets': wickets,
    }, SetOptions(merge: true));
  }

  void _updatePlayerStats(String type, dynamic outcome) {
    final matchDocRef = FirebaseFirestore.instance.collection('matches').doc(widget.matchId);

    if (type == 'run' || type == 'extra') {
      // Update batter stats
      final batterId = isBatter1OnStrike ? battingOrder[currentBatterIndex1] : battingOrder[currentBatterIndex2];
      final batterDocRef = matchDocRef.collection('batters').doc(batterId);
      batterDocRef.set({
        'runs': FieldValue.increment(outcome is int ? outcome : 0),
        'ballsFaced': FieldValue.increment(1)
      }, SetOptions(merge: true));

      // Update bowler stats
      final bowlerDocRef = matchDocRef.collection('bowlers').doc(bowlingOrder[currentBowlerIndex]);
      bowlerDocRef.set({
        'runsLost': FieldValue.increment(outcome is int ? outcome : 0),
        'ballsDelivered': FieldValue.increment(1)
      }, SetOptions(merge: true));
    }

    if (type == 'wicket') {
      // Update bowler stats for wickets
      final bowlerDocRef = matchDocRef.collection('bowlers').doc(bowlingOrder[currentBowlerIndex]);
      bowlerDocRef.set({
        'wicketsTaken': FieldValue.increment(1),
        'ballsDelivered': FieldValue.increment(1)
      }, SetOptions(merge: true));
    }
  }

  void _checkMatchFinished() {
    if (wickets >= 4 || currentOver > 5) {
      matchFinished = true;
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Match Finished"),
            content: Text("The match has finished. Please check the summary."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MatchSummary(matchId: widget.matchId),
                    ),
                  );
                },
                child: Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CricketMatchModel(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Edit Score Board"),
          backgroundColor: Colors.deepPurple,
        ),
        body: Consumer<CricketMatchModel>(
          builder: (context, model, child) {
            return FutureBuilder<List<CricketMatch>>(
              future: model.fetchTeams(widget.matchId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error fetching teams'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('No teams found'));
                } else {
                  final teamA = snapshot.data![0];
                  final teamB = snapshot.data![1];

                  // Populate batting order from Team A players
                  battingOrder = [
                    teamA.player1,
                    teamA.player2,
                    teamA.player3,
                    teamA.player4,
                    teamA.player5
                  ];

                  // Populate bowling order from Team B players
                  bowlingOrder = [
                    teamB.player1,
                    teamB.player2,
                    teamB.player3,
                    teamB.player4,
                    teamB.player5
                  ];

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("TEAM A: ${teamA.teamName}",
                                style: TextStyle(fontSize: 20)),
                            Text("TEAM B: ${teamB.teamName}",
                                style: TextStyle(fontSize: 20)),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text("$wickets/$score",
                                    style: TextStyle(fontSize: 30)),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 40),
                                child: Text(
                                    "OVER: $currentOver BALL: $currentBall",
                                    style: TextStyle(fontSize: 18)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      children: [
                                        Text(
                                            "BAT1: ${battingOrder[currentBatterIndex1]}",
                                            style: TextStyle(fontSize: 20)),
                                        SizedBox(width: 8),
                                        if (isBatter1OnStrike)
                                          Icon(Icons.sports_cricket,
                                              color: Colors.red),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 1),
                                    child: Row(
                                      children: [
                                        Text(
                                            "BAT2: ${battingOrder[currentBatterIndex2]}",
                                            style: TextStyle(fontSize: 20)),
                                        SizedBox(width: 8),
                                        if (!isBatter1OnStrike)
                                          Icon(Icons.sports_cricket,
                                              color: Colors.red),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 40),
                                child: Text(
                                    "BOWLER: ${bowlingOrder[currentBowlerIndex]}",
                                    style: TextStyle(fontSize: 20)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: "RUNS",
                              border: OutlineInputBorder(),
                            ),
                            items: <String>['0', '1', '2', '3', '4', '5', '6']
                                .map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: matchFinished ? null : _updateScore,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: "WICKETS",
                              border: OutlineInputBorder(),
                            ),
                            items: <String>[
                              'Bowled',
                              'Caught',
                              'Caught&Bowled',
                              'LBW',
                              'RUNOUT',
                              'HIT WICKET',
                              'Stumping'
                            ].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: matchFinished ? null : _updateWickets,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: "EXTRAS",
                              border: OutlineInputBorder(),
                            ),
                            items:
                            <String>['No Ball', 'Wide'].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: matchFinished ? null : _updateExtras,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text("RUNRATE: ${runRate.toStringAsFixed(2)}",
                              style: TextStyle(fontSize: 18)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MatchSummary(matchId: widget.matchId),
                                ),
                              );
                            },
                            child: Text("SUMMARY"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey, // Background color
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PlayerListPage(matchId: widget.matchId), // Navigate to PlayerListPage
                                ),
                              );
                            },
                            child: Text("SHOW PLAYERS"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue, // Background color
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }
}
