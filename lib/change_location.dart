import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/location_provider.dart';

class ChangeLocation extends StatefulWidget {
  const ChangeLocation({super.key});

  @override
  State<ChangeLocation> createState() => _ChangeLocationState();
}

class _ChangeLocationState extends State<ChangeLocation> {
  final TextEditingController _cityController = TextEditingController();
  String? _errorText;
  final RegExp cityCountryRegex = RegExp(r'^[a-zA-Z\s]+,[a-zA-Z\s]+$');

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Location'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Change Location',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Enter your city and country',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                           
                          ),
                        ),
                        const SizedBox(height: 24),
                
                        // Input field
                        TextField(
                          controller: _cityController,
                          textAlign: TextAlign.left,
                          decoration: InputDecoration(
                            hintText: 'Eg: Bengaluru,India',
                            prefixIcon: const Icon(Icons.location_city),
                            filled: true,
                            
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                
                        // Submit button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final input = _cityController.text.trim();
                              if (cityCountryRegex.hasMatch(input)) {
                                context.read<LocationProvider>().updateCityName(input);
                                FocusScope.of(context).unfocus();
                                Navigator.pop(context);
                              } else {
                                _errorText = ('Please enter in this format: City,country');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 5,
                            ),
                            child: const Text(
                              'Change location',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                
                          
                        ),
                        
                      ],
                      
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_errorText != null) Text(_errorText!, style: TextStyle(color: Colors.red)),
              ],
            ),
            
          ),
        ),
      ),
    );
  }
}
