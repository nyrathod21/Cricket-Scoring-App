import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';

class CricketMatch {
  late String id;
  late String teamName;
  late String player1;
  late String player2;
  late String player3;
  late String player4;
  late String player5;
  late String imageUrl;

  CricketMatch({
    required this.teamName,
    required this.player1,
    required this.player2,
    required this.player3,
    required this.player4,
    required this.player5,
    required this.imageUrl,
  });

  CricketMatch.fromJson(Map<String, dynamic> json, this.id)
      : teamName = json['teamName'],
        player1 = json['player1'],
        player2 = json['player2'],
        player3 = json['player3'],
        player4 = json['player4'],
        player5 = json['player5'],
        imageUrl = json['imageUrl'];

  Map<String, dynamic> toJson() => {
    'teamName': teamName,
    'player1': player1,
    'player2': player2,
    'player3': player3,
    'player4': player4,
    'player5': player5,
    'imageUrl': imageUrl,
  };
}

class CricketMatchModel extends ChangeNotifier {
  final List<CricketMatch> items = [];
  CollectionReference cricketMatchesCollection =
  FirebaseFirestore.instance.collection('cricketMatches');
  bool loading = false;

  CricketMatchModel() {
    fetch();
  }

  CricketMatch? getMatch(String? id) {
    if (id == null) return null;
    return items.firstWhereOrNull((match) => match.id == id);
  }

  Future<void> add(CricketMatch match) async {
    loading = true;
    notifyListeners();

    await cricketMatchesCollection.add(match.toJson());

    await fetch();
  }

  Future<void> updateMatch(String id, CricketMatch match) async {
    loading = true;
    notifyListeners();

    await cricketMatchesCollection.doc(id).set(match.toJson());

    await fetch();
  }

  Future<void> delete(String id) async {
    loading = true;
    notifyListeners();

    await cricketMatchesCollection.doc(id).delete();

    await fetch();
  }

  Future<void> addTeam(String matchId, String teamId, CricketMatch team) async {
    loading = true;
    notifyListeners();

    DocumentReference matchDocRef = cricketMatchesCollection.doc(matchId);
    CollectionReference teamsCollectionRef = matchDocRef.collection('teams');

    await teamsCollectionRef.doc(teamId).set(team.toJson());

    loading = false;
    notifyListeners();
  }

  Future<void> fetch() async {
    items.clear();

    loading = true;
    notifyListeners();

    var querySnapshot = await cricketMatchesCollection.get();

    for (var doc in querySnapshot.docs) {
      var match =
      CricketMatch.fromJson(doc.data()! as Map<String, dynamic>, doc.id);
      items.add(match);
    }

    await Future.delayed(const Duration(seconds: 2));

    loading = false;
    notifyListeners();
  }

  Future<List<CricketMatch>> fetchTeams(String matchId) async {
    var matchDocRef = cricketMatchesCollection.doc(matchId);
    var teamsSnapshot = await matchDocRef.collection('teams').get();

    return teamsSnapshot.docs.map((doc) {
      return CricketMatch.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }
}
