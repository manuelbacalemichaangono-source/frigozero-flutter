// Mise en forme des dates en français (sans package supplémentaire)
class OutilsDates {
  static const List<String> _jours = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];
  static const List<String> _mois = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
  ];

  static String _deuxChiffres(int n) => n.toString().padLeft(2, '0');

  // 25/12/2026
  static String courte(DateTime d) => '${_deuxChiffres(d.day)}/${_deuxChiffres(d.month)}/${d.year}';

  // Vendredi 25 décembre 2026
  static String longue(DateTime d) => '${_jours[d.weekday - 1]} ${d.day} ${_mois[d.month - 1]} ${d.year}';
}