import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'add_team_b_details.dart';
import 'cricket_match.dart';

class CricketMatchDetails extends StatefulWidget {
  final String? id;

  const CricketMatchDetails({Key? key, this.id}) : super(key: key);

  @override
  _CricketMatchDetailsState createState() => _CricketMatchDetailsState();
}

class _CricketMatchDetailsState extends State<CricketMatchDetails> {
  final _formKey = GlobalKey<FormState>();
  final teamANameController = TextEditingController();
  final player1Controller = TextEditingController();
  final player2Controller = TextEditingController();
  final player3Controller = TextEditingController();
  final player4Controller = TextEditingController();
  final player5Controller = TextEditingController();
  File? _image;
  String? _imageUrl;

  Future<void> _pickImage() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Choose an option"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Camera"),
              onTap: () async {
                Navigator.of(context).pop();
                final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
                if (pickedFile != null) {
                  setState(() {
                    _image = File(pickedFile.path);
                  });
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_album),
              title: Text("Gallery"),
              onTap: () async {
                Navigator.of(context).pop();
                final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  setState(() {
                    _image = File(pickedFile.path);
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<String> _uploadImage(File image) async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child('images/${DateTime.now().millisecondsSinceEpoch}');
      final uploadTask = storageRef.putFile(image);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print("Error uploading image: $e");
      return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final CricketMatchModel model = Provider.of<CricketMatchModel>(context);

    var adding = widget.id == null;

    if (!adding) {
      var match = model.getMatch(widget.id);
      if (match != null) {
        teamANameController.text = match.teamName;
        player1Controller.text = match.player1;
        player2Controller.text = match.player2;
        player3Controller.text = match.player3;
        player4Controller.text = match.player4;
        player5Controller.text = match.player5;
        _imageUrl = match.imageUrl;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(adding ? "Add Team A Details" : "Edit Team A Details"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            if (!adding) Text("Match Index ${widget.id}"),
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: _image != null ? FileImage(_image!) : (_imageUrl != null ? NetworkImage(_imageUrl!) : null),
                child: _image == null && _imageUrl == null ? Icon(Icons.add_a_photo, size: 40) : null,
              ),
            ),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Team A Name"),
                      controller: teamANameController,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Player 1"),
                      controller: player1Controller,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Player 2"),
                      controller: player2Controller,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Player 3"),
                      controller: player3Controller,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Player 4"),
                      controller: player4Controller,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Player 5"),
                      controller: player5Controller,
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (_formKey.currentState?.validate() ?? false) {
                          CricketMatch team = CricketMatch(
                            teamName: teamANameController.text,
                            player1: player1Controller.text,
                            player2: player2Controller.text,
                            player3: player3Controller.text,
                            player4: player4Controller.text,
                            player5: player5Controller.text,
                            imageUrl: _imageUrl ?? "",
                          );

                          if (_image != null) {
                            _imageUrl = await _uploadImage(_image!);
                            team.imageUrl = _imageUrl!;
                          }

                          // Create a new match
                          await model.add(team);
                          String matchId = model.items.last.id;

                          // Add Team A to the match
                          await model.addTeam(matchId, 'teamA', team);

                          if (adding) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => AddTeamBDetails(matchId: matchId)),
                            );
                          } else {
                            Navigator.pop(context);
                          }
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text("Save Team A Details and Add Team B Details"),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
