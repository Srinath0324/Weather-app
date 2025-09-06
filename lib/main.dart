import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/location_provider.dart';
import 'package:weather_app/weather_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';


void main() async{
  
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home : WeatherScreen(),
        theme: ThemeData.dark(useMaterial3: true),
      ),
    );
  }
}