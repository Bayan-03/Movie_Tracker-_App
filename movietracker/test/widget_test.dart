import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:movietracker/controllers/movie_controller.dart';
import 'package:movietracker/views/home_view.dart';

class FakeMovieController extends MovieController {
  @override
  Future<void> loadInitialData() async {}
}

void main() {
  tearDown(Get.reset);

  testWidgets('shows movie tracker shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      MovieTrackerAppHomeTest(controller: FakeMovieController()),
    );
    await tester.pump();

    expect(find.text('Movie Tracker'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });
}

class MovieTrackerAppHomeTest extends StatelessWidget {
  const MovieTrackerAppHomeTest({required this.controller, super.key});

  final MovieController controller;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeView(controller: controller),
    );
  }
}
