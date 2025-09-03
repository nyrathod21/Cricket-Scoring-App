import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import 'cricket_match.dart';
import 'edit_score_board.dart'; // Assuming you have a cricket match model named CricketMatch

class AddTeamBDetails extends StatefulWidget {
  final String matchId;

  const AddTeamBDetails({Key? key, required this.matchId}) : super(key: key);

  @override
  _AddTeamBDetailsState createState() => _AddTeamBDetailsState();
}

class _AddTeamBDetailsState extends State<AddTeamBDetails> {
  final _formKey = GlobalKey<FormState>();
  final teamBNameController = TextEditingController();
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Team B Details"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: _image != null ? FileImage(_image!) : null,
                child: _image == null ? Icon(Icons.add_a_photo, size: 40) : null,
              ),
            ),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Team B Name"),
                      controller: teamBNameController,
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
                          var teamB = CricketMatch(
                            teamName: teamBNameController.text,
                            player1: player1Controller.text,
                            player2: player2Controller.text,
                            player3: player3Controller.text,
                            player4: player4Controller.text,
                            player5: player5Controller.text,
                            imageUrl: _imageUrl ?? "", // Use the existing image URL if available
                          );

                          if (_image != null) {
                            _imageUrl = await _uploadImage(_image!);
                            teamB.imageUrl = _imageUrl!;
                          }

                          await Provider.of<CricketMatchModel>(context, listen: false)
                              .addTeam(widget.matchId, 'teamB', teamB);

                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditScoreBoard(matchId: widget.matchId),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text("Save Team B Details"),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
