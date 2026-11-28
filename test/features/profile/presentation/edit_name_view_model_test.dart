import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/features/auth/data/auth_providers.dart';
import 'package:mislukas/features/profile/data/profile_providers.dart';
import 'package:mislukas/features/profile/domain/repositories/profile_repository.dart';
import 'package:mislukas/features/profile/presentation/edit_name_view_model.dart';
import 'package:mislukas/features/profile/presentation/profile_view_model.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_profile_repository.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeProfileRepository profile;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthRepository(signedInAs: testUser);
    profile = FakeProfileRepository(auth);
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
    );
    addTearDown(container.dispose);
    container.listen(editNameViewModelProvider, (_, _) {});
    container.listen(profileViewModelProvider, (_, _) {});
  });

  EditNameState state() => container.read(editNameViewModelProvider);
  EditNameViewModel viewModel() =>
      container.read(editNameViewModelProvider.notifier);

  test('empieza con el nombre y el correo de la sesión, sin poder guardar', () {
    expect(state().name, 'Camila Rodríguez');
    expect(state().email, 'camila@ejemplo.com');
    expect(state().canSave, isFalse);
  });

  test('un nombre inválido no se puede guardar', () async {
    viewModel().setName('   ');
    expect(state().canSave, isFalse);
    viewModel().setName('a' * 61);
    expect(state().canSave, isFalse);
    // Mismo nombre con espacios: no cambió.
    viewModel().setName(' Camila Rodríguez ');
    expect(state().canSave, isFalse);

    await viewModel().save();
    expect(profile.savedNames, isEmpty);
  });

  test('guarda el nombre sin espacios y la sesión lo muestra', () async {
    viewModel().setName('  Camila Andrea  ');
    expect(state().canSave, isTrue);

    await viewModel().save();

    expect(profile.savedNames, ['Camila Andrea']);
    expect(state().saved, isTrue);
    expect(state().failure, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(currentUserProvider)?.name, 'Camila Andrea');
    expect(container.read(profileViewModelProvider).fullName, 'Camila Andrea');
    expect(container.read(profileViewModelProvider).initials, 'CA');
  });

  test('sin conexión avisa y conserva lo escrito', () async {
    profile.nextFailure = ProfileUpdateFailure.network;
    viewModel().setName('Camila Andrea');

    await viewModel().save();

    expect(state().saved, isFalse);
    expect(state().isSaving, isFalse);
    expect(state().name, 'Camila Andrea');
    expect(state().errorMessage, editNameOfflineMessage);
    expect(
      editNameOfflineMessage,
      'Necesitas conexión a internet para guardar el cambio.',
    );
    expect(container.read(currentUserProvider)?.name, 'Camila Rodríguez');

    // Al escribir se quita el aviso y se puede reintentar.
    viewModel().setName('Camila Andrea ');
    expect(state().errorMessage, isNull);
    await viewModel().save();
    expect(profile.savedNames, ['Camila Andrea']);
  });

  test('otro error muestra un mensaje genérico', () async {
    profile.nextFailure = ProfileUpdateFailure.unknown;
    viewModel().setName('Ana');
    await viewModel().save();
    expect(state().errorMessage, editNameErrorMessage);
  });
}
