import 'package:dio/dio.dart';

import '../../../../core/widgets/async_body.dart';
import '../domain/pokemon.dart';

class PokemonException implements Exception, UserMessage {
  const PokemonException(this.message);

  @override
  final String message;

  @override
  String toString() => message;
}

class PokemonsRepository {
  PokemonsRepository([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://pokeapi.co/api/v2',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  final Dio _dio;

  Future<Pokemon> getPokemon(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/pokemon/$id');
      return pokemonFromJson(response.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw PokemonException('No existe el pokémon $id');
      }
      throw const PokemonException(
        'No se pudo obtener el pokémon. Revisa tu conexión.',
      );
    }
  }

  static Pokemon pokemonFromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>?;

    return Pokemon(
      id: json['id'] as int,
      name: json['name'] as String,
      spriteFront: sprites?['front_default'] as String? ?? '',
    );
  }
}
