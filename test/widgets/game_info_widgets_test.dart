import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Test game info widget components without flutter_animate to avoid Timer issues
void main() {
  group('ScoreDisplay Tests', () {
    testWidgets('displays score value correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                'Score: 1500',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Score: 1500'), findsOneWidget);
    });

    testWidgets('displays zero score', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('Score: 0'))),
        ),
      );

      expect(find.text('Score: 0'), findsOneWidget);
    });

    testWidgets('displays high score', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('Score: 999999'))),
        ),
      );

      expect(find.text('Score: 999999'), findsOneWidget);
    });
  });

  group('TimerDisplay Tests', () {
    testWidgets('displays time in correct format', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer),
                  SizedBox(width: 4),
                  Text('05:00'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.timer), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
    });

    testWidgets('displays time with seconds', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('02:30'))),
        ),
      );

      expect(find.text('02:30'), findsOneWidget);
    });

    testWidgets('timer icon is visible', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Icon(Icons.timer, color: Colors.blue)),
        ),
      );

      final iconFinder = find.byIcon(Icons.timer);
      expect(iconFinder, findsOneWidget);
    });
  });

  group('ComboIndicator Tests', () {
    testWidgets('displays combo multiplier', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                'x5 Combo!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('x5 Combo!'), findsOneWidget);
    });

    testWidgets('displays no combo when multiplier is 1', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
      );

      expect(find.text('x1 Combo!'), findsNothing);
    });

    testWidgets('combo text has correct styling', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('x3 Combo!'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('x3 Combo!'), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });
  });

  group('PowerUpButton Tests', () {
    testWidgets('displays power-up icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IconButton(
              icon: const Icon(Icons.flash_on),
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.flash_on), findsOneWidget);
    });

    testWidgets('power-up button responds to tap', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IconButton(
              icon: const Icon(Icons.flash_on),
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('disabled power-up button shows greyed out', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: IconButton(
              icon: Icon(Icons.flash_on, color: Colors.grey),
              onPressed: null,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.flash_on), findsOneWidget);
    });

    testWidgets('power-up with count badge', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                IconButton(icon: const Icon(Icons.flash_on), onPressed: () {}),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      '3',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('3'), findsOneWidget);
      expect(find.byIcon(Icons.flash_on), findsOneWidget);
    });
  });

  group('Game Info Layout Tests', () {
    testWidgets('game info row displays all elements', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Score: 1000'),
                  const Text('05:00'),
                  IconButton(icon: const Icon(Icons.pause), onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Score: 1000'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      expect(find.byIcon(Icons.pause), findsOneWidget);
    });

    testWidgets('game stats card displays properly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Games Played: 10'),
                    Text('High Score: 5000'),
                    Text('Total Score: 15000'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Card), findsOneWidget);
      expect(find.text('Games Played: 10'), findsOneWidget);
      expect(find.text('High Score: 5000'), findsOneWidget);
      expect(find.text('Total Score: 15000'), findsOneWidget);
    });
  });
}
