import 'package:wanderlyapp/state/favorites_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:wanderlyapp/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:wanderlyapp/main.dart' as app;
import 'package:wanderlyapp/db_helper.dart';
import 'package:wanderlyapp/destinations_view_model.dart';
import 'package:wanderlyapp/data/chat_id.dart';
import 'package:wanderlyapp/services/presence_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android: profile, live data, favorites, offline cache, presence and chat',
    (tester) async {
      Future<void> waitFor(Finder finder, {int seconds = 40}) async {
        for (var i = 0; i < seconds * 2; i++) {
          await tester.pump(const Duration(milliseconds: 500));
          if (finder.evaluate().isNotEmpty) return;
        }
        fail('Did not find $finder');
      }

      Future<void> tap(Finder finder) async {
        await waitFor(finder);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump(const Duration(milliseconds: 600));
      }

      Future<void> back() async {
        Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
        await tester.pump(const Duration(milliseconds: 700));
      }

      await app.main();
      await tester.runAsync(() async {
        if (FirebaseAuth.instance.currentUser != null) {
          await PresenceService.stop();
          await FirebaseAuth.instance.signOut();
        }
      });
      await tester.pumpAndSettle();
      await tap(find.text('Toggle theme'));
      await tap(find.text('Start Exploring'));
      // A new user completes the form through the actual UI.
      await tap(find.text('Create an account'));
      final email = 'test${DateTime.now().millisecondsSinceEpoch}@example.com';
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), 'Wanderly123');
      await tap(find.widgetWithText(ElevatedButton, 'Create account'));
      await waitFor(find.text('Create Your Profile'), seconds: 90);
      await tap(find.text('Continue'));
      expect(find.text('Name is required'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Android Tester',
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byType(TextFormField).at(1),
                matching: find.byType(TextField),
              ),
            )
            .readOnly,
        isTrue,
      );
      await tester.enterText(find.byType(TextFormField).at(2), '01012345678');
      await tester.enterText(find.byType(TextFormField).at(3), 'City breaks');
      await tap(find.text('Continue'));
      await waitFor(find.text('Welcome, Android Tester!'));
      await tap(find.text('Browse Destinations'));
      await waitFor(find.text('Afghanistan'), seconds: 60);
      await tester.runAsync(() async {
        final cached = await DBHelper.getCachedDestinations();
        expect(cached.length, greaterThan(100));
        final uid = FirebaseAuth.instance.currentUser!.uid;
        final profile = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        expect(profile.data()!['name'], 'Android Tester');
      });
      await tap(find.byIcon(Icons.favorite_border).first);
      await tap(find.byTooltip('My Bucket List'));
      expect(find.byType(ListTile).evaluate().length, greaterThan(0));
      expect(find.byIcon(Icons.favorite), findsNothing);
      await back();
      await tester.runAsync(() async {
        final vm = DestinationsViewModel();
        final favorites = FavoritesCubit();
        await favorites.load();
        expect(favorites.state, isNotEmpty);
        await favorites.close();
        await vm.loadCachedDestinations();
        expect(vm.destinations.length, greaterThan(100));
        vm.dispose();
        final id = FirebaseAuth.instance.currentUser!.uid;
        await PresenceService.setOffline();
        expect(
          (await FirebaseDatabase.instance.ref('status/$id').get())
              .child('state')
              .value,
          'offline',
        );
        await PresenceService.setOnline();
        expect(
          (await FirebaseDatabase.instance.ref('status/$id').get())
              .child('state')
              .value,
          'online',
        );
      });
      await tap(find.byTooltip('My Profile'));
      await waitFor(find.text('Name: Android Tester'));
      await back();
      await tap(find.byTooltip('Travel Buddies'));
      await waitFor(find.text('Nour'));
      await tap(find.text('Nour'));
      await waitFor(find.text('Message'));
      await tap(find.byTooltip('Send message'));
      expect(find.text('Enter a message'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'x' * 501);
      await tap(find.byTooltip('Send message'));
      expect(find.text('Use 500 characters or fewer'), findsOneWidget);
      const message = 'Hello Nour from the Android emulator!';
      await tester.enterText(find.byType(TextFormField), message);
      await tap(find.byTooltip('Send message'));
      await waitFor(find.text(message));
      await tester.runAsync(() async {
        final db = FirebaseFirestore.instance;
        final peer = await db
            .collection('users')
            .where('email', isEqualTo: 'nour@example.com')
            .get();
        final messages = db
            .collection('chats')
            .doc(
              chatIdFor(
                FirebaseAuth.instance.currentUser!.uid,
                peer.docs.single.id,
              ),
            )
            .collection('messages');
        await db.waitForPendingWrites();
        expect(
          (await messages.where('text', isEqualTo: message).get()).docs,
          isNotEmpty,
        );
        await db.disableNetwork();
      });
      const offline = 'Queued while offline';
      await tester.enterText(find.byType(TextFormField), offline);
      await tap(find.byTooltip('Send message'));
      await waitFor(find.text(offline));
      await tester.runAsync(() async {
        await FirebaseFirestore.instance.enableNetwork();
        await FirebaseFirestore.instance.waitForPendingWrites();
      });
      // A second authenticated Firebase client replies as Nour.
      const reply = 'Hello back from Nour!';
      await tester.runAsync(() async {
        final peerApp = await Firebase.initializeApp(
          name: 'peer-test',
          options: DefaultFirebaseOptions.currentPlatform,
        );
        final peerAuth = FirebaseAuth.instanceFor(app: peerApp);
        await peerAuth.useAuthEmulator('10.0.2.2', 9099);
        final peerDb = FirebaseFirestore.instanceFor(app: peerApp);
        peerDb.useFirestoreEmulator('10.0.2.2', 8080);
        final credential = await peerAuth.signInWithEmailAndPassword(
          email: 'nour@example.com',
          password: 'Wanderly123',
        );
        final messages = peerDb
            .collection('chats')
            .doc(
              chatIdFor(
                FirebaseAuth.instance.currentUser!.uid,
                credential.user!.uid,
              ),
            )
            .collection('messages');
        await messages.add({
          'from': credential.user!.uid,
          'text': reply,
          'sentAt': FieldValue.serverTimestamp(),
        });
        await peerDb.waitForPendingWrites();
        await peerDb.terminate();
        await peerAuth.signOut();
        await peerApp.delete();
      });
      await waitFor(find.text(reply));
      // Sign out through My Profile and prove navigation returns to Start.
      await back();
      await back();
      await tap(find.byTooltip('My Profile'));
      await tap(find.byTooltip('Sign out'));
      await waitFor(find.text('Start Exploring'));
      expect(FirebaseAuth.instance.currentUser, isNull);
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
