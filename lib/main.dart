import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(WeatherApp());
}

class WeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  String _weatherInfo = 'Enter a city name to get weather';
  bool _isLoading = false;
  Map<String, dynamic>? _currentWeatherData;

  // Enhanced mock weather data
  final Map<String, Map<String, dynamic>> _mockWeatherData = {
    'mumbai': {
      'temp': 28,
      'desc': 'partly cloudy',
      'city': 'Mumbai',
      'country': 'IN',
      'humidity': 78,
      'windSpeed': 12,
      'feelsLike': 32,
      'icon': '⛅',
    },
    'delhi': {
      'temp': 25,
      'desc': 'haze',
      'city': 'Delhi',
      'country': 'IN',
      'humidity': 65,
      'windSpeed': 8,
      'feelsLike': 28,
      'icon': '🌫️',
    },
    'bangalore': {
      'temp': 22,
      'desc': 'overcast clouds',
      'city': 'Bangalore',
      'country': 'IN',
      'humidity': 82,
      'windSpeed': 6,
      'feelsLike': 24,
      'icon': '☁️',
    },
    'chennai': {
      'temp': 30,
      'desc': 'clear sky',
      'city': 'Chennai',
      'country': 'IN',
      'humidity': 85,
      'windSpeed': 15,
      'feelsLike': 35,
      'icon': '☀️',
    },
    'kolkata': {
      'temp': 27,
      'desc': 'scattered clouds',
      'city': 'Kolkata',
      'country': 'IN',
      'humidity': 72,
      'windSpeed': 10,
      'feelsLike': 30,
      'icon': '⛅',
    },
    'new york': {
      'temp': 15,
      'desc': 'light rain',
      'city': 'New York',
      'country': 'US',
      'humidity': 60,
      'windSpeed': 18,
      'feelsLike': 13,
      'icon': '🌧️',
    },
    'london': {
      'temp': 12,
      'desc': 'fog',
      'city': 'London',
      'country': 'GB',
      'humidity': 90,
      'windSpeed': 5,
      'feelsLike': 10,
      'icon': '🌫️',
    },
    'tokyo': {
      'temp': 18,
      'desc': 'few clouds',
      'city': 'Tokyo',
      'country': 'JP',
      'humidity': 55,
      'windSpeed': 12,
      'feelsLike': 20,
      'icon': '⛅',
    },
  };

  // Function to get coordinates for a city using Open-Meteo Geocoding API
  Future<Map<String, double>?> _getCoordinates(String city) async {
    try {
      final url =
          'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(city)}&count=1&language=en&format=json';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          final result = data['results'][0];
          return {
            'latitude': result['latitude'].toDouble(),
            'longitude': result['longitude'].toDouble(),
          };
        }
      }
    } catch (e) {
      print('Geocoding failed: $e');
    }
    return null;
  }

  // Function to get weather icon based on weather code
  String _getWeatherIconFromCode(int weatherCode, bool isDay) {
    // WMO Weather interpretation codes
    switch (weatherCode) {
      case 0:
        return isDay ? '☀️' : '🌙'; // Clear sky
      case 1:
      case 2:
      case 3:
        return isDay ? '⛅' : '☁️'; // Partly cloudy
      case 45:
      case 48:
        return '🌫️'; // Fog
      case 51:
      case 53:
      case 55:
        return '🌦️'; // Drizzle
      case 56:
      case 57:
        return '🌧️'; // Freezing drizzle
      case 61:
      case 63:
      case 65:
        return '🌧️'; // Rain
      case 66:
      case 67:
        return '🌧️'; // Freezing rain
      case 71:
      case 73:
      case 75:
        return '❄️'; // Snow
      case 77:
        return '❄️'; // Snow grains
      case 80:
      case 81:
      case 82:
        return '🌦️'; // Rain showers
      case 85:
      case 86:
        return '❄️'; // Snow showers
      case 95:
        return '⛈️'; // Thunderstorm
      case 96:
      case 99:
        return '⛈️'; // Thunderstorm with hail
      default:
        return isDay ? '🌤️' : '🌙';
    }
  }

  // Function to get weather description from weather code
  String _getWeatherDescription(int weatherCode) {
    switch (weatherCode) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
        return 'Fog';
      case 48:
        return 'Depositing rime fog';
      case 51:
        return 'Light drizzle';
      case 53:
        return 'Moderate drizzle';
      case 55:
        return 'Dense drizzle';
      case 56:
        return 'Light freezing drizzle';
      case 57:
        return 'Dense freezing drizzle';
      case 61:
        return 'Slight rain';
      case 63:
        return 'Moderate rain';
      case 65:
        return 'Heavy rain';
      case 66:
        return 'Light freezing rain';
      case 67:
        return 'Heavy freezing rain';
      case 71:
        return 'Slight snow fall';
      case 73:
        return 'Moderate snow fall';
      case 75:
        return 'Heavy snow fall';
      case 77:
        return 'Snow grains';
      case 80:
        return 'Slight rain showers';
      case 81:
        return 'Moderate rain showers';
      case 82:
        return 'Violent rain showers';
      case 85:
        return 'Slight snow showers';
      case 86:
        return 'Heavy snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
        return 'Thunderstorm with slight hail';
      case 99:
        return 'Thunderstorm with heavy hail';
      default:
        return 'Unknown';
    }
  }

  Future<void> _getWeather() async {
    if (_cityController.text.isEmpty) {
      setState(() {
        _weatherInfo = 'Please enter a city name';
        _currentWeatherData = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final city = _cityController.text.trim();

    // Try Open-Meteo API first
    try {
      // First, get coordinates for the city
      final coordinates = await _getCoordinates(city);

      if (coordinates != null) {
        // Get weather data using coordinates
        final weatherUrl =
            'https://api.open-meteo.com/v1/forecast'
            '?latitude=${coordinates['latitude']}'
            '&longitude=${coordinates['longitude']}'
            '&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m'
            '&timezone=auto';

        final weatherResponse = await http.get(Uri.parse(weatherUrl));

        if (weatherResponse.statusCode == 200) {
          final weatherData = json.decode(weatherResponse.body);
          final current = weatherData['current'];

          setState(() {
            _currentWeatherData = {
              'temp': current['temperature_2m'].round(),
              'desc': _getWeatherDescription(current['weather_code']),
              'city': city
                  .split(' ')
                  .map((word) => word.capitalize())
                  .join(' '),
              'country': 'Global', // Open-Meteo provides global coverage
              'humidity': current['relative_humidity_2m'].round(),
              'windSpeed': (current['wind_speed_10m']).round(),
              'feelsLike': current['apparent_temperature'].round(),
              'icon': _getWeatherIconFromCode(
                current['weather_code'],
                current['is_day'] == 1,
              ),
            };
            _weatherInfo = '';
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      print('Open-Meteo API failed: $e');
    }

    // Fallback to mock data if API fails
    await Future.delayed(Duration(milliseconds: 500));

    final cityLower = city.toLowerCase();
    if (_mockWeatherData.containsKey(cityLower)) {
      final weather = _mockWeatherData[cityLower]!;
      setState(() {
        _currentWeatherData = weather;
        _weatherInfo = '';
        _isLoading = false;
      });
    } else {
      setState(() {
        _weatherInfo =
            'City not found.\n\nTry: Mumbai, Delhi, Chennai,\nBangalore, New York, London';
        _currentWeatherData = null;
        _isLoading = false;
      });
    }
  }

  Widget _buildWeatherDisplay() {
    if (_currentWeatherData == null) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _weatherInfo,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.blue.shade50, Colors.indigo.shade50],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.2),
              blurRadius: 25,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // City Name and Country
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.shade200,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  _currentWeatherData!.containsKey('fullLocation')
                      ? _currentWeatherData!['fullLocation']
                      : '${_currentWeatherData!['city']}, ${_currentWeatherData!['country']}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 20),

              // Weather Icon and Temperature
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentWeatherData!['icon'],
                    style: TextStyle(fontSize: 60),
                  ),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_currentWeatherData!['temp']}°',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                          color: Colors.grey.shade800,
                          height: 1,
                        ),
                      ),
                      Text(
                        'C',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Weather Description
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _currentWeatherData!['desc'].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.indigo.shade700,
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 20),

              // Weather Details Grid
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.shade100, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildWeatherDetail(
                      '💧',
                      'Humidity',
                      '${_currentWeatherData!['humidity']}%',
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey.shade300,
                    ),
                    _buildWeatherDetail(
                      '💨',
                      'Wind',
                      '${_currentWeatherData!['windSpeed']} km/h',
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey.shade300,
                    ),
                    _buildWeatherDetail(
                      '🌡️',
                      'Feels Like',
                      '${_currentWeatherData!['feelsLike']}°C',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(String icon, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: TextStyle(fontSize: 16)),
        SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade800,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade400,
              Colors.blue.shade600,
              Colors.indigo.shade700,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // App Title
                SizedBox(height: 16),
                Text(
                  '🌤️ Weather App',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black26,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),

                // Search Card
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 15,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _cityController,
                        style: TextStyle(fontSize: 16),
                        decoration: InputDecoration(
                          labelText: 'Enter City Name',
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.blue.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                              color: Colors.blue.shade600,
                              width: 2,
                            ),
                          ),
                          prefixIcon: Icon(
                            Icons.location_city,
                            color: Colors.blue.shade600,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _getWeather,
                          child: _isLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text('Loading...'),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.search, size: 18),
                                    SizedBox(width: 6),
                                    Text(
                                      'Get Weather',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // Enhanced Weather Display - Now with flexible sizing
                Expanded(child: _buildWeatherDisplay()),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Extension to capitalize strings
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}
