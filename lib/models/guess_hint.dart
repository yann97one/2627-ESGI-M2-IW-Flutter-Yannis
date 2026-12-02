import 'character.dart';

enum HintState { correct, wrong, higher, lower }

class GuessHint {
  final String label;
  final String value;
  final HintState state;

  const GuessHint(this.label, this.value, this.state);
}

const _statusFr = {'Alive': 'Vivant', 'Dead': 'Mort', 'unknown': 'Inconnu'};
const _genderFr = {
  'Male': 'Homme',
  'Female': 'Femme',
  'Genderless': 'Sans genre',
  'unknown': 'Inconnu',
};

/// Compare le personnage proposé au personnage du jour.
List<GuessHint> compareCharacters(Character guess, Character target) {
  HintState eq(String a, String b) =>
      a == b ? HintState.correct : HintState.wrong;

  // Pour les épisodes : la flèche indique où se trouve la réponse.
  final HintState episodes;
  if (guess.episodeCount == target.episodeCount) {
    episodes = HintState.correct;
  } else if (guess.episodeCount < target.episodeCount) {
    episodes = HintState.higher;
  } else {
    episodes = HintState.lower;
  }

  return [
    GuessHint(
      'Statut',
      _statusFr[guess.status] ?? guess.status,
      eq(guess.status, target.status),
    ),
    GuessHint('Espèce', guess.species, eq(guess.species, target.species)),
    GuessHint(
      'Genre',
      _genderFr[guess.gender] ?? guess.gender,
      eq(guess.gender, target.gender),
    ),
    GuessHint(
      'Origine',
      guess.origin.name,
      eq(guess.origin.name, target.origin.name),
    ),
    GuessHint(
      'Position',
      guess.location.name,
      eq(guess.location.name, target.location.name),
    ),
    GuessHint('Épisodes', '${guess.episodeCount}', episodes),
  ];
}
