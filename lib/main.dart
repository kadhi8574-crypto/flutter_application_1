import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// MAIN ENTRY POINT
void main() => runApp(WeatherApp());

// ROOT APP WIDGET - Sets up MaterialApp theme
class WeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: WeatherScreen(), // Main screen
    );
  }
}

// MAIN SCREEN - StatefulWidget because data changes
class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // VARIABLES - App state management
  final TextEditingController _cityController = TextEditingController();
  final String _apiKey = '0eadc86a080e46317f8979a7a620aa42';
  String _weatherInfo = 'Enter a city name to get weather';
  bool _isLoading = false;
  Map<String, dynamic>? _weatherData; // Stores API response

  // API CALL FUNCTION - Fetches weather data
  Future<void> _getWeather() async {
    // Input validation
    if (_cityController.text.isEmpty) {
      setState(() {
        _weatherInfo = 'Please enter a city name';
        _weatherData = null;
      });
      return;
    }

    // Show loading state
    setState(() => _isLoading = true);

    try {
      // Build API URL
      final city = _cityController.text.trim();
      final url =
          'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$_apiKey&units=metric';

      // Make HTTP request
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // SUCCESS - Parse JSON and update state
        final data = json.decode(response.body);
        setState(() {
          _weatherData = {
            'city': data['name'],
            'country': data['sys']['country'],
            'temp': data['main']['temp'].round(),
            'desc': data['weather'][0]['description'],
            'humidity': data['main']['humidity'],
            'windSpeed': (data['wind']['speed'] * 3.6).round(),
            'feelsLike': data['main']['feels_like'].round(),
            'icon': _getWeatherIcon(data['weather'][0]['main']),
          };
          _weatherInfo = '';
        });
      } else {
        // ERROR - Show error message
        final error = json.decode(response.body);
        setState(() {
          _weatherInfo = error['message'] ?? 'City not found';
          _weatherData = null;
        });
      }
    } catch (e) {
      // NETWORK ERROR - Handle exceptions
      setState(() {
        _weatherInfo = 'Network error. Please check your connection.';
        _weatherData = null;
      });
    } finally {
      // Always hide loading
      setState(() => _isLoading = false);
    }
  }

  // HELPER FUNCTION - Maps weather type to emoji
  String _getWeatherIcon(String main) {
    final icons = {
      'clear': '☀️',
      'clouds': '☁️',
      'rain': '🌧️',
      'drizzle': '🌦️',
      'thunderstorm': '⛈️',
      'snow': '❄️',
      'mist': '🌫️',
      'fog': '🌫️',
    };
    return icons[main.toLowerCase()] ?? '🌤️';
  }

  // WEATHER DISPLAY WIDGET - Shows weather data or message
  Widget _buildWeatherCard() {
    if (_weatherData == null) {
      // NO DATA - Show message
      return Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: EdgeInsets.all(20),
          child: Text(
            _weatherInfo,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // HAS DATA - Show weather information
    return Card(
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.blue[100]!],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // LOCATION BADGE
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue[600],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_weatherData!['city']}, ${_weatherData!['country']}',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 20),

            // TEMPERATURE & ICON ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_weatherData!['icon'], style: TextStyle(fontSize: 50)),
                SizedBox(width: 10),
                Text(
                  '${_weatherData!['temp']}°C',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w300),
                ),
              ],
            ),
            SizedBox(height: 10),

            // WEATHER DESCRIPTION
            Text(
              _weatherData!['desc'].toString().toUpperCase(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.blue[700],
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: 20),

            // WEATHER DETAILS ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetail('💧', 'Humidity', '${_weatherData!['humidity']}%'),
                _buildDetail(
                  '💨',
                  'Wind',
                  '${_weatherData!['windSpeed']} km/h',
                ),
                _buildDetail(
                  '🌡️',
                  'Feels Like',
                  '${_weatherData!['feelsLike']}°C',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // DETAIL WIDGET - Reusable component for weather details
  Widget _buildDetail(String icon, String label, String value) {
    return Column(
      children: [
        Text(icon, style: TextStyle(fontSize: 16)),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        Text(
          value,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // MAIN BUILD METHOD - Builds the UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // GRADIENT BACKGROUND
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[400]!, Colors.blue[600]!, Colors.indigo[700]!],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(height: 20),

                // APP TITLE
                Text(
                  '🌤️ Weather App',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 30),

                // SEARCH INPUT CARD
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // TEXT INPUT FIELD
                        TextField(
                          controller: _cityController,
                          decoration: InputDecoration(
                            labelText: 'Enter City Name',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: Icon(
                              Icons.location_city,
                              color: Colors.blue[600],
                            ),
                          ),
                        ),
                        SizedBox(height: 12),

                        // SEARCH BUTTON
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : _getWeather, // Disable when loading
                            // ignore: sort_child_properties_last
                            child: _isLoading
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text('Loading...'),
                                    ],
                                  )
                                : Text('Get Weather'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[600],
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // WEATHER DISPLAY AREA
                Expanded(child: _buildWeatherCard()),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
