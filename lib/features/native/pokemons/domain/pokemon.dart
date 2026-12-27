class Pokemon {
  const Pokemon({
    required this.id,
    required this.name,
    required this.spriteFront,
  });

  final int id;
  final String name;

  /// Vacío si la PokeAPI no tiene imagen para este pokémon.
  final String spriteFront;
}
