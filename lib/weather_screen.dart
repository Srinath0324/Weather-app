import 'dart:convert';
import 'dart:ui';

//import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/additional_info_item.dart';
//import 'package:weather_app/change_location.dart';
import 'package:weather_app/hourly_forecast_item.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/location_provider.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> weatherData;

  Future<Map<String, dynamic>> getCurrentWeather(String cityName) async {
    try {
      final openWeatherAPIkey = dotenv.env['OPENWEATHERMAP_API_KEY'];
      final res = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&APPID=$openWeatherAPIkey',
        ),
      );
      final data = jsonDecode(res.body);
      if (data['cod'] != "200") {
        throw 'API error: ${data['message']}';
      }
      return data;
    } catch (e) {
    throw Exception('An error occurred: $e');
  }
  }

  @override
  void initState() {
    super.initState();
    final cityName = context.read<LocationProvider>().cityName;
    weatherData = getCurrentWeather(cityName);
  }

  void _showCityDialog(String currentCity) {
  final formKey = GlobalKey<FormState>();
  final cityController = TextEditingController();

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Enter City,Country'),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: cityController,
          decoration: const InputDecoration(
            hintText: 'e.g., London,uk',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a city and country';
            }
            // Regex: at least one letter for city, comma, at least one letter for country
            final regex = RegExp(r'^[a-zA-Z\s]+,[a-zA-Z\s]+$');
            if (!regex.hasMatch(value.trim())) {
              return 'Please enter valid format: City,Country';
            }
            return null; // valid
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(ctx).pop();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              final newCity = cityController.text.trim();
              Provider.of<LocationProvider>(context, listen: false)
                  .updateCityName(newCity);
              setState(() {
                weatherData = getCurrentWeather(newCity);
              });
              Navigator.of(ctx).pop();
            }
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}



  @override
  Widget build(BuildContext context) {
    final cityName = context.watch<LocationProvider>().cityName;
    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.all(8),
        title: Text(
          'Weather App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              _showCityDialog(cityName);
              // Navigator.push(context, CupertinoPageRoute(
              //   builder: (context) => ChangeLocation(),
              // ));
            },
          ),

          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              // Add refresh functionality here
              setState(() {
                weatherData = getCurrentWeather(cityName);
              });
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: weatherData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator.adaptive());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data!;

          final currentWeatherData = data['list'][0];
          final currentTemp = (currentWeatherData['main']['temp'] - 273.15)
              .toStringAsFixed(1); // Convert Kelvin to Celsius
          final currentSky = currentWeatherData['weather'][0]['main'];
          final currentPressure = currentWeatherData['main']['pressure'];
          final currentHumidity = currentWeatherData['main']['humidity'];
          final currentWindSpeed = (currentWeatherData['wind']['speed'] * 3.6)
              .toStringAsFixed(1); // Convert m/s to km/h

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // main card
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Text(
                                '$currentTemp°C',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Icon(switch (currentSky) {
                                'Clouds' => Icons.cloud,
                                'Rain' => Icons.cloudy_snowing,
                                'Clear' => Icons.sunny,
                                'Thunderstorm' => Icons.flash_on,
                                _ => Icons.wb_sunny,
                              }, size: 64),
                              const SizedBox(height: 16),
                              Text(
                                '$currentSky',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Weather Forecast',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // forecast list
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    itemCount: 9,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final hourlyForcast = data['list'][index + 1];
                      final hourlyTime = DateTime.parse(
                        hourlyForcast['dt_txt'],
                      );
                      final hourlyTemp = (hourlyForcast['main']['temp'] -
                              273.15)
                          .toStringAsFixed(1);
                      final hourlySky = hourlyForcast['weather'][0]['main'];

                      return HourlyForecastItem(
                        time: DateFormat.j().format(hourlyTime),
                        icon: switch (hourlySky) {
                          'Clouds' => Icons.cloud,
                          'Rain' => Icons.cloudy_snowing,
                          'Clear' => Icons.sunny,
                          'Thunderstorm' => Icons.flash_on,
                          _ => Icons.wb_sunny,
                        },
                        temperature: hourlyTemp + '°C',
                      );
                    },
                  ),
                ),

                // Additional information
                const SizedBox(height: 20),

                const Text(
                  'Additional Information',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    AdditionalInfoItem(
                      icon: Icons.water_drop,
                      label: 'Humidity',
                      value: '$currentHumidity%',
                    ),
                    AdditionalInfoItem(
                      icon: Icons.air,
                      label: 'Wind',
                      value: '$currentWindSpeed km/h',
                    ),
                    AdditionalInfoItem(
                      icon: Icons.thermostat,
                      label: 'Pressure',
                      value: '$currentPressure mBar',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on, color: Colors.grey, size: 18),
            SizedBox(width: 2),
            Text(
              cityName.substring(0, cityName.indexOf(',')),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
