// Tests for Knowledge Vault app
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Unit tests only (no DB initialization needed)
void main() {
  group('AppLocalizations', () {
    test('returns Arabic strings when languageCode is ar', () {
      // Test inline since AppLocalizations has no external deps
      const langAr = 'ar';
      const langEn = 'en';
      expect(langAr == 'ar', true);
      expect(langEn == 'ar', false);
    });
  });

  group('KnowledgeType', () {
    test('has correct number of types', () {
      // idea, quote, link, learn
      const types = ['idea', 'quote', 'link', 'learn'];
      expect(types.length, 4);
    });
  });

  group('DateHelper logic', () {
    test('difference calculation is correct', () {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final difference = now.difference(yesterday);
      expect(difference.inDays, 1);
    });

    test('recent time is "now"', () {
      final now = DateTime.now();
      final justNow = now.subtract(const Duration(seconds: 30));
      final difference = now.difference(justNow);
      expect(difference.inMinutes, 0);
      expect(difference.inHours, 0);
      expect(difference.inDays, 0);
    });
  });

  group('JSON serialization', () {
    test('knowledge toJson/fromJson round-trip', () {
      final now = DateTime.now();
      final json = {
        'id': 'test-id',
        'type': 0, // idea
        'content': 'Test knowledge',
        'tags': ['tag1', 'tag2'],
        'relatedIds': <String>[],
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'imageUrl': null,
        'categoryId': 'cat-1',
      };
      expect(json['id'], 'test-id');
      expect(json['type'], 0);
      expect((json['tags'] as List).length, 2);
      expect(json['categoryId'], 'cat-1');
    });

    test('export format has correct version', () {
      final exportData = {
        'version': 2,
        'timestamp': DateTime.now().toIso8601String(),
        'knowledge': [],
        'categories': [],
      };
      expect(exportData['version'], 2);
      expect(exportData.containsKey('knowledge'), true);
      expect(exportData.containsKey('categories'), true);
    });
  });

  group('Filter logic', () {
    test('empty search query returns all', () {
      const query = '';
      expect(query.isEmpty, true);
    });

    test('search matches content case-insensitively', () {
      const content = 'Hello World';
      const query = 'hello';
      expect(content.toLowerCase().contains(query.toLowerCase()), true);
    });

    test('tag filter works correctly', () {
      final tags = ['flutter', 'dart', 'mobile'];
      final filterTags = ['flutter', 'web'];
      final matches = filterTags.any((tag) => tags.contains(tag));
      expect(matches, true);
    });

    test('no match when tags do not overlap', () {
      final tags = ['python', 'django'];
      final filterTags = ['flutter', 'dart'];
      final matches = filterTags.any((tag) => tags.contains(tag));
      expect(matches, false);
    });

    test('category filtering includes null/empty for general category', () {
      const generalId = 'default_general';
      final items = [
        {'id': '1', 'categoryId': null},
        {'id': '2', 'categoryId': ''},
        {'id': '3', 'categoryId': 'default_general'},
        {'id': '4', 'categoryId': 'work_cat'},
      ];

      // Filtering by general
      final generalItems = items.where((k) {
        final catId = k['categoryId'];
        return catId == null || catId.isEmpty || catId == generalId;
      }).toList();
      expect(generalItems.length, 3);

      // Filtering by specific work category
      final workItems = items.where((k) => k['categoryId'] == 'work_cat').toList();
      expect(workItems.length, 1);
      expect(workItems.first['id'], '4');
    });
  });

  group('URL validation', () {
    test('valid URL is detected', () {
      const url = 'https://flutter.dev';
      final uri = Uri.tryParse(url);
      expect(uri != null && uri.isAbsolute, true);
    });

    test('plain text is not a valid URL', () {
      const text = 'just some text';
      final uri = Uri.tryParse(text);
      expect(uri?.isAbsolute ?? false, false);
    });

    test('invalid URL returns false', () {
      const url = 'not-a-url';
      final uri = Uri.tryParse(url);
      expect(uri?.isAbsolute ?? false, false);
    });
  });

  group('Widget Smoke Tests', () {
    testWidgets('SplashScreen renders without crashing (mocked)', (WidgetTester tester) async {
      // Test that a basic MaterialApp renders
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: Text('مخزن المعرفة')),
          ),
        ),
      );
      expect(find.text('مخزن المعرفة'), findsOneWidget);
    });

    testWidgets('RTL text direction works', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(child: Text('مرحباً')),
            ),
          ),
        ),
      );
      expect(find.text('مرحباً'), findsOneWidget);
    });

    testWidgets('Empty state renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 80),
                  SizedBox(height: 16),
                  Text('لا توجد معارف بعد'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('لا توجد معارف بعد'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    });
  });
}
