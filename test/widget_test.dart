import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Weather App UI test', (WidgetTester tester) async {
    // Build the WeatherApp and trigger a frame.
    await tester.pumpWidget(WeatherApp());

    // Verify the presence of the text field and button.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Enter a city name to get weather'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Get Weather'), findsOneWidget);

    // Enter a city name in the text field.
    await tester.enterText(find.byType(TextField), 'Mumbai');
    expect(find.text('Mumbai'), findsOneWidget);

    // Tap the "Get Weather" button.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Weather'));
    await tester.pump();

    // Verify that the loading indicator is shown
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the API call to complete (mock wait)
    await tester.pump(Duration(seconds: 3));
  });

  testWidgets('Weather App shows error for empty input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(WeatherApp());

    // Tap the button without entering any city
    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Weather'));
    await tester.pump();

    // Should show error message
    expect(find.text('Please enter a city name'), findsOneWidget);
  });

  testWidgets('Weather App UI elements are present', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(WeatherApp());

    // Check if all UI elements are present
    expect(find.text('Weather App'), findsOneWidget);
    expect(find.byIcon(Icons.location_city), findsOneWidget);
    expect(find.text('Enter City Name'), findsOneWidget);
  });
}
