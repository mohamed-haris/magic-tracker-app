import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magic_fit/main.dart';

void main() {
  group('App Integration Tests', () {
    testWidgets('should launch app successfully', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MagicApp()));
      await tester.pumpAndSettle();
      expect(find.text('MAGIC Fitness'), findsOneWidget);
    });

    testWidgets('should show empty state initially', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MagicApp()));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}
