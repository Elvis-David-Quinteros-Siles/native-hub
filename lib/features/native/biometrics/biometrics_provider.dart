import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

final localAuthenticationProvider = Provider<LocalAuthentication>(
  (ref) => LocalAuthentication(),
);

final canCheckBiometricsProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(localAuthenticationProvider).canCheckBiometrics,
);

enum AuthStatus {
  notAuthenticated('No autenticado'),
  authenticating('Autenticando...'),
  authenticated('Autenticado');

  const AuthStatus(this.label);

  final String label;
}

typedef AuthState = ({AuthStatus status, String message});

class BiometricsNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => (status: AuthStatus.notAuthenticated, message: '');

  Future<void> authenticate() async {
    if (state.status == AuthStatus.authenticating) return;
    state = (status: AuthStatus.authenticating, message: '');

    AuthState result;
    try {
      final ok = await ref
          .read(localAuthenticationProvider)
          .authenticate(
            localizedReason: 'Por favor, autentícate para continuar',
          );
      result = ok
          ? (status: AuthStatus.authenticated, message: 'Hecho')
          : (status: AuthStatus.notAuthenticated, message: 'No reconocido');
    } on LocalAuthException catch (error) {
      result = (
        status: AuthStatus.notAuthenticated,
        message: _messageFor(error),
      );
    } catch (error) {
      result = (status: AuthStatus.notAuthenticated, message: '$error');
    }

    if (ref.mounted) state = result;
  }

  String _messageFor(LocalAuthException error) => switch (error.code) {
    LocalAuthExceptionCode.userCanceled => 'Cancelado por el usuario',
    LocalAuthExceptionCode.noBiometricsEnrolled =>
      'No hay biométricos registrados',
    LocalAuthExceptionCode.noBiometricHardware =>
      'El dispositivo no tiene lector biométrico',
    LocalAuthExceptionCode.noCredentialsSet => 'No hay un PIN configurado',
    LocalAuthExceptionCode.temporaryLockout => 'Demasiados intentos fallidos',
    LocalAuthExceptionCode.biometricLockout =>
      'Desbloquea el teléfono con tu PIN y vuelve a intentarlo',
    _ => error.description ?? error.code.name,
  };
}

final biometricsProvider = NotifierProvider<BiometricsNotifier, AuthState>(
  BiometricsNotifier.new,
);
