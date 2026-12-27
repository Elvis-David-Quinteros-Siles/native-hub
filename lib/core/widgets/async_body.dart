import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Error cuyo texto ya está escrito para el usuario.
abstract interface class UserMessage {
  String get message;
}

String friendlyError(Object error) => switch (error) {
  UserMessage(:final message) => message,
  DioException() => 'No hay conexión con el servidor. Revisa tu internet.',
  MissingPluginException() || PlatformException(code: 'NO_SENSOR') =>
    'Este teléfono no puede usar esta función.',
  _ => 'Algo falló: $error',
};

/// Muestra un [AsyncValue] con los estados de carga y error de toda la app.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      error: (error, _) => MessageBody(
        message: friendlyError(error),
        action: 'Reintentar',
        onAction: onRetry,
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

/// Mensaje centrado con una acción opcional, para errores y listas vacías.
class MessageBody extends StatelessWidget {
  const MessageBody({
    super.key,
    required this.message,
    this.action,
    this.onAction,
  });

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final action = this.action;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, height: 1.45),
            ),
            if (action != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(action)),
            ],
          ],
        ),
      ),
    );
  }
}
