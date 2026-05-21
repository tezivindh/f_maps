import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:maps_flutter/screens/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setup(); 
  runApp(ProviderScope(child: const MyApp()));
}


Future<void> setup() async {
  await dotenv.load(fileName: ".env");
  
  final token = dotenv.env['MAPBOX_ACCESS_TOKEN'];

  if (token == null || token.isEmpty|| !token.startsWith("pk.")) {
    throw Exception(
      "Invalid Mapbox access token \n"
      "Expected: starts with 'pk.' \n"
      "Got: $token"
      );
  }
  MapboxOptions.setAccessToken(token);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maps Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const MapScreen(),
    );
  }
}

