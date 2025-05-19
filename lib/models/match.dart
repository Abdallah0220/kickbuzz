class Match {
  final String id;
  final String homeTeam;
  final String awayTeam;
  final String homeTeamLogo;
  final String awayTeamLogo;
  final DateTime dateTime;
  final String league;
  final int? homeScore;
  final int? awayScore;
  final String status;

  Match({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeTeamLogo,
    required this.awayTeamLogo,
    required this.dateTime,
    required this.league,
    this.homeScore,
    this.awayScore,
    this.status = 'pending',
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    final fixture = json['fixture'];
    final teams = json['teams'];
    final home = teams['home'] ?? {};
    final away = teams['away'] ?? {};
    final score = json['score'] ?? {};
    
    return Match(
      id: fixture['id'].toString(),
      homeTeam: home['name'] ?? 'N/A',
      awayTeam: away['name'] ?? 'N/A',
      homeTeamLogo: home['logo'] ?? '',
      awayTeamLogo: away['logo'] ?? '',
      dateTime: DateTime.parse(fixture['date']),
      league: json['league']['name'] ?? 'N/A',
      homeScore: score['fulltime'] != null ? score['fulltime']['home'] ?? 0 : 0,
      awayScore: score['fulltime'] != null ? score['fulltime']['away'] ?? 0 : 0,
      status: fixture['status']['short'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'homeTeam': homeTeam,
      'awayTeam': awayTeam,
      'homeTeamLogo': homeTeamLogo,
      'awayTeamLogo': awayTeamLogo,
      'dateTime': dateTime.toIso8601String(),
      'league': league,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'status': status,
    };
  }
}
