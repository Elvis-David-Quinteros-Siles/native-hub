import 'package:material_ui/material_ui.dart';

const _palette = [
  Color(0xFF3C7568),
  Color(0xFFB4481F),
  Color(0xFF3F689B),
  Color(0xFF56752A),
  Color(0xFF7C6BB0),
  Color(0xFF9A5B1C),
];

/// Color de fondo de cada pokémon; todos admiten texto blanco encima.
Color pokemonColor(int id) => _palette[(id - 1) ~/ 3 % _palette.length];

class PokemonSprite extends StatelessWidget {
  const PokemonSprite({super.key, required this.url, this.size});

  final String url;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.catching_pokemon,
      color: Colors.white70,
      size: size == null ? null : size! * 0.6,
    );

    return SizedBox.square(
      dimension: size,
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              fit: BoxFit.contain,
              // Los sprites son pixel art: se amplían sin difuminar.
              filterQuality: FilterQuality.none,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
