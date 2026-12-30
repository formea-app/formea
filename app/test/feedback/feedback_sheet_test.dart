import 'dart:async';
import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/feedback/feedback_sheet.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  late FakeCloud cloud;
  late CloudAccount account;

  setUp(() {
    cloud = FakeCloud();
    account = cloud.account();
  });

  Future<void> openFromHome(WidgetTester tester) async {
    await pumpApp(tester, await memoryServices(cloud: account), width: 390);
    await frames(tester, 8);
    await tester.tap(_key('home:more'));
    await frames(tester, 8);
    await tester.tap(_key('home:feedback'));
    await frames(tester, 12);
    expect(find.byType(FeedbackSheet), findsOneWidget);
  }

  BoardButton sendButton(WidgetTester tester) =>
      tester.widget<BoardButton>(_key('feedback:send'));

  testWidgets(
    'not offered in a build without a cloud',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 390);
      await tester.tap(_key('home:more'));
      await frames(tester, 8);
      expect(_key('home:feedback'), findsNothing);
      await tester.tapAt(const Offset(4, 700));
      await frames(tester, 8);
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(_key('settings:account:signIn'), findsNothing);
      expect(_key('settings:feedback'), findsNothing);
    },
  );

  testWidgets(
    'offered in Settings, signed out, saying what goes with the text',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(
        tester,
        await memoryServices(cloud: account),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      final list = find
          .ancestor(
            of: _key('settings:account:signIn'),
            matching: find.byType(Scrollable),
          )
          .first
          .evaluate()
          .single;
      await tester.scrollUntilVisible(
        _key('settings:feedback'),
        200,
        scrollable: find.byElementPredicate((e) => identical(e, list)),
      );
      await frames(tester, 4);
      await tester.tap(_key('settings:feedback'));
      await frames(tester, 12);
      expect(find.byType(FeedbackSheet), findsOneWidget);
      expect(
        find.text(
          'Sent with your message: the app version, the platform and the '
          'language. Nothing else about you.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'sends the kind and the text, with the progress in the button, then '
    'thanks and closes',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final hold = Completer<void>();
      cloud.feedbackHold = hold.future;
      await openFromHome(tester);
      await tester.tap(find.text('Idea'));
      await frames(tester, 4);
      await tester.enterText(_key('feedback:text'), 'Dark paper, please.');
      await frames(tester, 2);
      expect(find.text('19 / 2,000'), findsOneWidget);
      bool editing() => tester
          .widget<EditableText>(
            find.descendant(
              of: _key('feedback:text'),
              matching: find.byType(EditableText),
            ),
          )
          .focusNode
          .hasFocus;
      expect(editing(), isTrue);
      await tester.tap(_key('feedback:sentAlong'));
      await frames(tester, 2);
      expect(editing(), isFalse);

      await tester.tap(_key('feedback:send'));
      await frames(tester, 2);
      expect(sendButton(tester).busy, isTrue);
      expect(find.byType(FeedbackSheet), findsOneWidget);

      hold.complete();
      await frames(tester, 12);
      expect(find.byType(FeedbackSheet), findsNothing);
      expect(find.text('Thanks! We read every message.'), findsOneWidget);
      final body = jsonDecode(cloud.to('/api/feedback').single.body) as Map;
      expect(body['kind'], 'idea');
      expect(body['body'], 'Dark paper, please.');
      expect(body['platform'], 'ios');
      expect(body['locale'], 'en');
    },
  );

  testWidgets(
    'a failure keeps the text, says why in the sheet and offers Retry',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      cloud.feedbackAnswer = (503, {'error': 'unavailable'});
      await openFromHome(tester);
      await tester.enterText(_key('feedback:text'), 'The pen skips.');
      await frames(tester, 2);
      await tester.tap(_key('feedback:send'));
      await frames(tester, 12);
      expect(find.byType(FeedbackSheet), findsOneWidget);
      expect(_key('feedback:error'), findsOneWidget);
      expect(
        find.text(
          'The message could not be sent right now. Retry in a moment.',
        ),
        findsOneWidget,
      );
      expect(find.text('The pen skips.'), findsOneWidget);
      expect(sendButton(tester).label, 'Retry');
      expect(sendButton(tester).busy, isFalse);

      cloud.offline = true;
      await tester.tap(_key('feedback:send'));
      await frames(tester, 12);
      expect(
        find.text(
          'Could not reach the server. Check your connection and retry.',
        ),
        findsOneWidget,
      );
      expect(find.text('The pen skips.'), findsOneWidget);

      cloud
        ..offline = false
        ..feedbackAnswer = (201, {'ok': true});
      await tester.tap(_key('feedback:send'));
      await frames(tester, 12);
      expect(find.byType(FeedbackSheet), findsNothing);
      expect(cloud.to('/api/feedback'), hasLength(2));
    },
  );

  testWidgets(
    'with no text there is nothing to send',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await openFromHome(tester);
      expect(sendButton(tester).onPressed, isNull);
      await tester.tap(_key('feedback:send'));
      await frames(tester, 6);
      await tester.enterText(_key('feedback:text'), '   \n  ');
      await frames(tester, 2);
      expect(sendButton(tester).onPressed, isNull);
      await tester.tap(_key('feedback:send'));
      await frames(tester, 6);
      expect(cloud.to('/api/feedback'), isEmpty);
      expect(find.byType(FeedbackSheet), findsOneWidget);
    },
  );

  testWidgets(
    'the field stops at 2,000 characters',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await openFromHome(tester);
      await tester.enterText(_key('feedback:text'), 'x' * 2100);
      await frames(tester, 2);
      expect(find.text('2,000 / 2,000'), findsOneWidget);
      expect(sendButton(tester).onPressed, isNotNull);
    },
  );
}
