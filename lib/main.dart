import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'cricket_match.dart';
import 'cricket_match_details.dart';
import 'firebase_options.dart';
import 'previous_matches.dart';
import 'package:firebase_storage/firebase_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => CricketMatchModel(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Crick MAX Home Page'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('lib/3.jpg'), // Replace with your background image path
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(height: 20), // Add some spacing
              Column(
                children: [
                  SizedBox(height: 10), // Add some spacing
                  Image.asset(
                    'lib/1.jpeg', // Replace with your image path
                    width: 100, // Adjust width as needed
                    height: 100, // Adjust height as needed
                  ),
                  SizedBox(height: 10), // Add some spacing
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CricketMatchDetails()),
                      );
                    },
                    child: Text("Create a New Match"),
                  ),
                ],
              ),
              SizedBox(height: 20), // Add some spacing
              Column(
                children: [
                  SizedBox(height: 10), // Add some spacing
                  Image.asset(
                    'lib/2.jpeg', // Replace with your image path
                    width: 100, // Adjust width as needed
                    height: 100, // Adjust height as needed
                  ),
                  SizedBox(height: 10), // Add some spacing
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PreviousMatches()), // Navigate to PreviousMatches
                      );
                    },
                    child: Text("Previous Matches"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
