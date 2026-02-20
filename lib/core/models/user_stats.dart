class UserStats {
  int wins, losses, draws, totalPlays;

  UserStats({
    required this.wins,
    required this.losses,
    required this.draws,
    required this.totalPlays,
  });

  static UserStats fromJson(Map<String, dynamic> json) {
    return UserStats(
      wins: json['wins'] ?? 0,
      losses: json['losses'] ?? 0,
      draws: json['draws'] ?? 0,
      totalPlays: json['totalPlays'] ?? 0,
    );
  }

  Map<String, int> toJson() {
    return {
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'totalPlays': totalPlays,
    };
  }
}
