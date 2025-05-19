import 'package:flutter/material.dart';
import '../models/match.dart';
import '../services/football_api_service.dart';

class FootballProvider extends ChangeNotifier {
  final FootballApiService _apiService = FootballApiService();
  List<Match> _matches = [];
  bool _isLoading = false;
  String? _error;

  List<Match> get matches => _matches;
  bool get isLoading => _isLoading;
  String? get error => _error;

  FootballProvider() {
    fetchMatches();
  }

  Future<void> fetchMatches() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final matches = await _apiService.getMatches();
      if (matches == null) {
        _error = 'No matches found';
        _matches = [];
      } else {
        _matches = matches;
        _error = null;
      }
    } catch (e) {
      _error = 'Failed to load matches: $e';
      _matches = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await fetchMatches();
  }
}
