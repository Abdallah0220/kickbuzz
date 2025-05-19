import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/match.dart';

class MatchCard extends StatelessWidget {
  final Match match;
  final int index;

  const MatchCard({
    super.key,
    required this.match,
    required this.index,
  });

  Color _getStatusColor(BuildContext context) {
    switch (match.status) {
      case 'LIVE':
        return Theme.of(context).colorScheme.primary;
      case 'FT':
        return Theme.of(context).colorScheme.onSurface.withOpacity(0.6);
      case 'NS':
        return Theme.of(context).colorScheme.secondary;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  String _getStatusText() {
    switch (match.status) {
      case 'LIVE':
        return 'LIVE';
      case 'FT':
        return 'FINISHED';
      case 'NS':
        return 'UPCOMING';
      default:
        return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final textScaler = MediaQuery.textScalerOf(context);
    final paddingScale = size.width * 0.04; // 4% of screen width
    final fontScale = textScaler.scale(1.0); // Base font scaling
    final isLive = match.status == 'LIVE';

    return GestureDetector(
      onTap: () {
        // Placeholder for navigating to match details
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tapped on ${match.homeTeam} vs ${match.awayTeam}')),
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: paddingScale * 0.5, vertical: paddingScale * 0.3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(paddingScale * 0.8),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface.withOpacity(0.95),
              Theme.of(context).colorScheme.surface.withOpacity(0.85),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: paddingScale * 0.8,
              offset: const Offset(0, 4),
            ),
          ],
          border: isLive
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 1.5,
                )
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(paddingScale * 0.8),
          child: Padding(
            padding: EdgeInsets.all(paddingScale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        match.league,
                        style: GoogleFonts.poppins(
                          fontSize: fontScale * 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Text(
                      _formatDateTime(match.dateTime),
                      style: GoogleFonts.poppins(
                        fontSize: fontScale * 12,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: paddingScale * 0.5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: _buildTeamSection(
                        context,
                        team: match.homeTeam,
                        score: match.homeScore,
                        isHome: true,
                        fontScale: fontScale,
                        paddingScale: paddingScale,
                      ),
                    ),
                    _buildStatusBadge(context, fontScale, paddingScale, isLive),
                    Expanded(
                      child: _buildTeamSection(
                        context,
                        team: match.awayTeam,
                        score: match.awayScore,
                        isHome: false,
                        fontScale: fontScale,
                        paddingScale: paddingScale,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: (index * 100).ms)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        )
        .slideY(
          begin: 0.2,
          end: 0.0,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildTeamSection(
    BuildContext context, {
    required String team,
    required int? score,
    required bool isHome,
    required double fontScale,
    required double paddingScale,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: isHome ? MainAxisAlignment.start : MainAxisAlignment.end,
          children: [
            // Placeholder for team logo
            Container(
              width: fontScale * 30,
              height: fontScale * 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              ),
              child: Icon(
                Icons.sports_soccer,
                size: fontScale * 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(width: paddingScale * 0.5),
            Flexible(
              child: Text(
                team,
                style: GoogleFonts.poppins(
                  fontSize: fontScale * 15,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: isHome ? TextAlign.left : TextAlign.right,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        if (score != null)
          Padding(
            padding: EdgeInsets.only(top: paddingScale * 0.5),
            child: Text(
              score.toString(),
              style: GoogleFonts.poppins(
                fontSize: fontScale * 22,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatusBadge(
    BuildContext context,
    double fontScale,
    double paddingScale,
    bool isLive,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: paddingScale * 0.8,
        vertical: paddingScale * 0.4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getStatusColor(context),
            _getStatusColor(context).withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(paddingScale * 0.5),
        boxShadow: isLive
            ? [
                BoxShadow(
                  color: _getStatusColor(context).withOpacity(0.4),
                  blurRadius: paddingScale * 0.6,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Text(
        _getStatusText(),
        style: GoogleFonts.poppins(
          fontSize: fontScale * 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ).animate(target: isLive ? 1.0 : 0.0).fade(
          duration: 1000.ms,
          begin: 0.6,
          end: 1.0,
          curve: Curves.easeInOut,
        );
  }

  String _formatDateTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}