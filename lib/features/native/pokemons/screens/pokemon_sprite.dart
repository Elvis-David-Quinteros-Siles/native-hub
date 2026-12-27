import 'package:material_ui/material_ui.dart';

class PokemonSprite extends StatelessWidget {
  const PokemonSprite({super.key, required this.url, this.size});

  final String url;
  final double? size;

  @override
  Widget build(BuildContext context) {
    const placeholder = Icon(Icons.catching_pokemon, color: Colors.grey);
    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      fit: BoxFit.contain,
      width: size,
      height: size,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
