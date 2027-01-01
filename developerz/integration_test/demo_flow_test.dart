import 'package:developerz/main.dart' as app;
import 'package:developerz/services/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:integration_test/integration_test.dart';

/// Goes through the app as a demo developer, against a real local server with the demo data.
/// It removes the project it adds and leaves votes and follows as the seed made them.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('browse, log in, vote, follow, manage a project, search and log out', (tester) async {
    ImagePickerPlatform.instance = _OnePicture();
    await const TokenStore().clear();
    app.main();
    await tester.waitFor(find.text('Recently joined developers'));

    await tester.tapAndSettle(find.text('Log in'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'asha@demo.developerz.test',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'demo-pass-123');
    await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Log in'));
    await tester.waitFor(find.text('Recently joined developers'));
    expect(find.text('Log in'), findsNothing);

    // Vote: Asha upvoted Tempo in the demo data. Switching moves the vote, both ways.
    await tester.tapAndSettle(find.text('Projects'));
    await tester.tapAndSettle(find.text('Tempo'));
    await tester.waitFor(find.text('Upvote  1'));
    await tester.tapAndSettle(find.text('Downvote  0'));
    await tester.waitFor(find.text('Downvote  1'));
    expect(find.text('Upvote  0'), findsOneWidget);
    await tester.tapAndSettle(find.text('Upvote  0'));
    await tester.waitFor(find.text('Upvote  1'));

    // Follow and unfollow the developer of that project.
    await tester.tapAndSettle(find.text('by Tara Bose'));
    await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Follow'));
    await tester.waitFor(find.widgetWithText(OutlinedButton, 'Following'));
    await tester.tapAndSettle(find.widgetWithText(OutlinedButton, 'Following'));
    await tester.waitFor(find.widgetWithText(FilledButton, 'Follow'));
    await tester.goBack();
    await tester.goBack();

    // Add a project with a picture, change it and delete it.
    await tester.tapAndSettle(find.byTooltip('Open navigation menu'));
    await tester.tapAndSettle(find.text('Add a project'));
    await tester.tapAndSettle(find.text('Add a picture (optional)'));
    await tester.waitFor(find.bySemanticsLabel('Chosen picture'));
    await tester.type('Project name', 'Integration check');
    await tester.type('Description', 'Added by an automated test.');
    await tester.type('Add a technology', 'Dart,');
    await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Add project'));
    await tester.waitFor(find.text('Integration check'));

    await tester.tapAndSettle(find.text('Integration check'));
    await tester.tapAndSettle(find.text('Edit'));
    await tester.type('Project name', 'Integration check 2');
    await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Save project'));
    await tester.waitFor(find.text('Integration check 2'));
    await tester.tapAndSettle(find.text('Delete'));
    await tester.tapAndSettle(find.text('Delete').last);
    await tester.waitFor(find.text('Project deleted'));
    expect(find.text('Integration check 2'), findsNothing);

    await tester.tapAndSettle(find.text('Search'));
    await tester.enterText(find.byType(TextField), 'rust');
    await tester.tapAndSettle(find.text('Lintbox'));
    await tester.waitFor(find.textContaining('Upvote'));
    await tester.goBack();
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.waitFor(find.text('Nothing found for "zzzz"'));

    await tester.tapAndSettle(find.byTooltip('Open navigation menu'));
    await tester.tapAndSettle(find.text('Log out'));
    await tester.waitFor(find.text('Log in'));
  });
}

extension on WidgetTester {
  /// Pumps until [finder] matches, since real requests take a while.
  Future<void> waitFor(Finder finder) async {
    final deadline = DateTime.now().add(const Duration(seconds: 15));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) fail('Did not appear: $finder');
      await pump(const Duration(milliseconds: 100));
    }
    await pumpAndSettle();
  }

  Future<void> tapAndSettle(Finder finder) async {
    await waitFor(finder);
    if (finder.hitTestable().evaluate().isEmpty) {
      await ensureVisible(finder.first);
      await pumpAndSettle();
    }
    await tap(finder.first);
    await pumpAndSettle();
  }

  Future<void> type(String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await ensureVisible(field);
    await enterText(field, text);
    await pumpAndSettle();
  }

  Future<void> goBack() => tapAndSettle(find.byTooltip('Back'));
}

/// Stands in for the photo library, which a test cannot tap.
class _OnePicture extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    final ByteData data = await rootBundle.load('assets/images/developer.png');
    return XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png');
  }
}
