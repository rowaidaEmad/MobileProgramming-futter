import 'package:flutter_test/flutter_test.dart';
import 'package:wanderlyapp/state/favorites_cubit.dart';

void main() {
  group('FavoritesCubit', () {
    test('starts empty', () {
      final cubit = FavoritesCubit();
      addTearDown(cubit.close);

      expect(cubit.state, isEmpty);
    });
    test('adds Japan', () {
      final cubit = FavoritesCubit();
      addTearDown(cubit.close);
      cubit.toggle('Japan');
      expect(cubit.state, contains('Japan'));
    });
    test('removes Japan on the second toggle', () {
      final cubit = FavoritesCubit();
      addTearDown(cubit.close);
      cubit.toggle('Japan');
      cubit.toggle('Japan');
      expect(cubit.state, isEmpty);
    });
    test('emits a new set', () {
      final cubit = FavoritesCubit();
      addTearDown(cubit.close);
      final oldState = cubit.state;
      cubit.toggle('Italy');
      expect(identical(oldState, cubit.state), isFalse);
    });
  });
}
