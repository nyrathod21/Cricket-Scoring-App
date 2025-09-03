import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'dart:io';

class MatchSummary extends StatefulWidget {
  final String matchId;

  const MatchSummary({Key? key, required this.matchId}) : super(key: key);

  @override
  _MatchSummaryState createState() => _MatchSummaryState();
}

class _MatchSummaryState extends State<MatchSummary> {
  late Future<Map<String, dynamic>> _summaryData;
  File? _image;

  @override
  void initState() {
    super.initState();
    _summaryData = _fetchSummaryData();
  }

  Future<Map<String, dynamic>> _fetchSummaryData() async {
    final matchDoc = await FirebaseFirestore.instance.collection('matches').doc(widget.matchId).get();
    final battersSnapshot = await matchDoc.reference.collection('batters').get();
    final bowlersSnapshot = await matchDoc.reference.collection('bowlers').get();
    final ballOutcomesSnapshot = await matchDoc.reference.collection('ballOutcomes').get();

    return {
      'match': matchDoc.data(),
      'batters': battersSnapshot.docs.map((doc) => {'name': doc.id, ...doc.data()}).toList(),
      'bowlers': bowlersSnapshot.docs.map((doc) => {'name': doc.id, ...doc.data()}).toList(),
      'ballOutcomes': ballOutcomesSnapshot.docs.map((doc) => {'over': doc.id, ...doc.data()}).toList(),
    };
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
  }

  Future<void> _uploadImage() async {
    if (_image == null) return;

    final storageRef = FirebaseStorage.instance.ref().child('match_images').child(widget.matchId);
    await storageRef.putFile(_image!);

    final imageUrl = await storageRef.getDownloadURL();
    // You can save the imageUrl to Firestore if needed
  }

  Future<void> _shareMatchSummary(Map<String, dynamic> summary) async {
    final String matchSummaryJson = jsonEncode(summary);
    await Share.share(matchSummaryJson, subject: 'Match Summary');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Match Summary"),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _summaryData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error fetching summary'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No summary data found'));
          } else {
            final matchData = snapshot.data!['match'];
            final batters = snapshot.data!['batters'] ?? [];
            final bowlers = snapshot.data!['bowlers'] ?? [];
            final ballOutcomes = snapshot.data!['ballOutcomes'] ?? [];
            final summary = {
              'match': matchData,
              'batters': batters,
              'bowlers': bowlers,
              'ballOutcomes': ballOutcomes,
            };

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Match Summary", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 16),
                  Text("Match Data: ${matchData.toString()}", style: TextStyle(fontSize: 18)),
                  SizedBox(height: 16),
                  Text("Batters:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ...batters.map((batter) {
                    final name = batter['name'];
                    final runs = batter['runs'] ?? 0;
                    final ballsFaced = batter['ballsFaced'] ?? 0;
                    return Text('$name: $runs runs, $ballsFaced balls faced', style: TextStyle(fontSize: 18));
                  }).toList(),
                  SizedBox(height: 16),
                  Text("Bowlers:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ...bowlers.map((bowler) {
                    final name = bowler['name'];
                    final runsLost = bowler['runsLost'] ?? 0;
                    final ballsDelivered = bowler['ballsDelivered'] ?? 0;
                    final wicketsTaken = bowler['wicketsTaken'] ?? 0;
                    return Text('$name: $runsLost runs lost, $ballsDelivered balls delivered, $wicketsTaken wickets taken', style: TextStyle(fontSize: 18));
                  }).toList(),
                  SizedBox(height: 16),
                  Text("Ball Outcomes:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ...ballOutcomes.map((outcome) {
                    final over = outcome['over'];
                    final ball = outcome['ball'];
                    final type = outcome['type'];
                    final result = outcome['result'];
                    final batter = outcome['batter'];
                    final bowler = outcome['bowler'];
                    return Text('Over $over Ball $ball: $type - $result (Batter: $batter, Bowler: $bowler)', style: TextStyle(fontSize: 16));
                  }).toList(),
                  SizedBox(height: 16),
                  if (_image != null)
                    Image.file(_image!),
                  ElevatedButton(
                    onPressed: _pickImage,
                    child: Text("Pick Image"),
                  ),
                  ElevatedButton(
                    onPressed: _uploadImage,
                    child: Text("Upload Image"),
                  ),
                  ElevatedButton(
                    onPressed: () => _shareMatchSummary(summary),
                    child: Text("Share Match Summary"),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}


