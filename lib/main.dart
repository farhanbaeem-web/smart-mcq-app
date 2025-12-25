import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyC67-sWUehhi6tR5mJ_DD_DaxH5fJDT6fg",
      authDomain: "smart-mcq-app.firebaseapp.com",
      databaseURL: "https://smart-mcq-app-default-rtdb.firebaseio.com",
      projectId: "smart-mcq-app",
      storageBucket: "smart-mcq-app.appspot.com",
      messagingSenderId: "264427861588",
      appId: "1:264427861588:web:2928b542dda0a837fe1fc1",
    ),
  );

  runApp(const SmartMCQApp());
}
