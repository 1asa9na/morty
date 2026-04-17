import 'package:rickandmorty/features/home/domain/entities/character.dart';

enum HomeSortField { id, name, episodes }

enum HomeSortDirection { ascending, descending }

List<Character> sortCharacters(
  Iterable<Character> characters, {
  required HomeSortField field,
  required HomeSortDirection direction,
}) {
  final sortedCharacters = characters.toList();

  sortedCharacters.sort((left, right) {
    final comparison = switch (field) {
      HomeSortField.id => left.id.compareTo(right.id),
      HomeSortField.name => _compareByName(left, right),
      HomeSortField.episodes => _compareByEpisodes(left, right),
    };

    return direction == HomeSortDirection.ascending
        ? comparison
        : -comparison;
  });

  return sortedCharacters;
}

int _compareByName(Character left, Character right) {
  final nameComparison = left.name.toLowerCase().compareTo(
    right.name.toLowerCase(),
  );
  if (nameComparison != 0) {
    return nameComparison;
  }

  return left.id.compareTo(right.id);
}

int _compareByEpisodes(Character left, Character right) {
  final episodesComparison = left.episodes.compareTo(right.episodes);
  if (episodesComparison != 0) {
    return episodesComparison;
  }

  return left.id.compareTo(right.id);
}
