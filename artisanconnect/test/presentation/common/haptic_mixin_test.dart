import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artisanconnect/presentation/common/haptic_mixin.dart';

void main() {
  group('HapticFeedbackHelper', () {
    setUp(() {
      // Clear any previous haptic feedback calls
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('toggle calls HapticFeedback.mediumImpact', (tester) async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      });

      HapticFeedbackHelper.toggle();
      await tester.pump();

      expect(calls, contains('HapticFeedbackType.mediumImpact'));
    });

    testWidgets('error calls HapticFeedback.heavyImpact', (tester) async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      });

      HapticFeedbackHelper.error();
      await tester.pump();

      expect(calls, contains('HapticFeedbackType.heavyImpact'));
    });

    testWidgets(
        'conditional fires feedback when accessibleNavigation is false',
        (tester) async {
      var fired = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              // When accessibleNavigation is false (default), feedback should fire
              HapticFeedbackHelper.conditional(() => fired = true, context);
              return const Scaffold(body: Text('test'));
            },
          ),
        ),
      );

      expect(fired, isTrue);
    });

    testWidgets(
        'conditional skips feedback when accessibleNavigation is true',
        (tester) async {
      var fired = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              // Wrap with accessibleNavigation = true
              return MediaQuery(
                data: const MediaQueryData(accessibleNavigation: true),
                child: Builder(
                  builder: (innerContext) {
                    HapticFeedbackHelper.conditional(
                        () => fired = true, innerContext);
                    return const Scaffold(body: Text('test'));
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(fired, isFalse);
    });
  });
}
