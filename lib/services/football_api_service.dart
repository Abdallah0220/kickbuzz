import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match.dart';

/// Football data from api-sports.
///
/// No key lives in this file. Supply it at build time:
///
///   flutter run --dart-define=FOOTBALL_API_KEY=your-key
///
/// A key compiled into an app can still be read off the device, so published
/// builds should route requests through the `football` Edge Function instead
/// (see docs/SUPABASE.md).
class FootballApiService {
  static const String _baseUrl = 'https://v3.football.api-sports.io';
  static const String _apiKey = String.fromEnvironment('FOOTBALL_API_KEY');

  Future<List<Match>> getMatches() async {
    try {
      print('Fetching matches from API...');
      print('Base URL: $_baseUrl');
      
      final response = await http.get(
        Uri.parse('$_baseUrl/fixtures?league=39&season=2023'),
        headers: {
          'x-rapidapi-key': _apiKey,
          'x-rapidapi-host': 'v3.football.api-sports.io',
        },
      );

      print('API Response Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = json.decode(response.body);
          print('Raw API Response: $data');
          
          final List<dynamic> fixtures = data['response'] ?? [];
          print('Number of fixtures found: ${fixtures.length}');
          
          if (fixtures.isEmpty) {
            print('No fixtures found in response');
            return [];
          }

          return fixtures.map((fixture) {
            try {
              print('Parsing match: $fixture');
              return Match.fromJson(fixture);
            } catch (e) {
              print('Error parsing match: $e');
              print('Match data: $fixture');
              return Match(
                id: 'error',
                homeTeam: 'Error',
                awayTeam: 'Error',
                homeTeamLogo: '',
                awayTeamLogo: '',
                dateTime: DateTime.now(),
                league: 'Error',
                homeScore: 0,
                awayScore: 0,
                status: 'error',
              );
            }
          }).toList();
        } catch (e) {
          print('Error parsing JSON: $e');
          throw Exception('Error parsing API response: $e');
        }
      } else {
        throw Exception('Failed to load matches: ${response.statusCode}. Response: ${response.body}');
      }
    } catch (e) {
      print('Error in getMatches: $e');
      throw Exception('Error fetching matches: $e');
    }
  }

  Future<Map<String, dynamic>> getLeagueStandings(int leagueId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/standings?league=$leagueId&season=2023'),
        headers: {
          'x-rapidapi-key': _apiKey,
          'x-rapidapi-host': 'v3.football.api-sports.io',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load standings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching standings: $e');
    }
  }
}
