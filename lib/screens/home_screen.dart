import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/match.dart';
import '../widgets/match_card.dart';
import '../providers/theme_provider.dart';
import '../providers/football_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final size = MediaQuery.of(context).size;
    final textScaler = MediaQuery.textScalerOf(context);
    final double paddingScale = size.width * 0.05; // 5% of screen width
    final double fontScale = textScaler.scale(1.0); // Base font scaling
    final double appBarHeight = size.height * 0.18; // 18% of screen height

    return Scaffold(
      body: Consumer<FootballProvider>(
        builder: (context, footballProvider, child) {
          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                expandedHeight: appBarHeight.clamp(120, 160),
                floating: true,
                pinned: true,
                elevation: 6,
                shadowColor: Colors.black.withOpacity(0.3),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary.withOpacity(0.6),
                        ],
                        stops: [0.0, 1.0],
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: size.height * 0.06),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: paddingScale),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'KickBuzz',
                                  style: GoogleFonts.poppins(
                                    fontSize: fontScale * 30,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 8.0,
                                        color: Colors.black.withOpacity(0.2),
                                        offset: const Offset(2, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              _buildIconButton(
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    themeProvider.themeMode == ThemeMode.dark
                                        ? Icons.light_mode
                                        : Icons.dark_mode,
                                    key: ValueKey(themeProvider.themeMode),
                                    size: fontScale * 26,
                                    color: Colors.white,
                                  ),
                                ),
                                onPressed: () => themeProvider.toggleTheme(),
                              ),
                              _buildLanguageMenu(fontScale, paddingScale, themeProvider),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: paddingScale,
                    vertical: paddingScale * 0.6,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(paddingScale * 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: paddingScale * 0.8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search matches...',
                        hintStyle: GoogleFonts.poppins(
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                          fontSize: fontScale * 16,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          size: fontScale * 24,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: ScaleTransition(
                                  scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                                    CurvedAnimation(
                                      parent: _animationController,
                                      curve: Curves.easeInOut,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.clear,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    size: fontScale * 24,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(paddingScale * 0.8),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: paddingScale * 0.8,
                          horizontal: paddingScale,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(paddingScale * 0.8),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.trim().toLowerCase();
                        });
                      },
                    ),
                  ),
                ),
              ),
            ],
            body: footballProvider.isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FadeTransition(
                          opacity: _animationController,
                          child: Icon(
                            Icons.sports_soccer,
                            size: fontScale * 60,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        SizedBox(height: paddingScale),
                        Text(
                          'Loading matches...',
                          style: GoogleFonts.poppins(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: fontScale * 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : footballProvider.error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Theme.of(context).colorScheme.error,
                              size: fontScale * 60,
                            ),
                            SizedBox(height: paddingScale),
                            Text(
                              footballProvider.error!,
                              style: GoogleFonts.poppins(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: fontScale * 18,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: paddingScale),
                            ElevatedButton(
                              onPressed: () {
                                footballProvider.refreshData();
                              },
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: paddingScale * 2,
                                  vertical: paddingScale,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(paddingScale * 0.6),
                                ),
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor: Colors.black.withOpacity(0.2),
                              ),
                              child: Text(
                                'Retry',
                                style: GoogleFonts.poppins(
                                  fontSize: fontScale * 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : DefaultTabController(
                        length: 3,
                        child: Column(
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(
                                horizontal: paddingScale,
                                vertical: paddingScale * 0.4,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(paddingScale * 0.6),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: paddingScale * 0.6,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TabBar(
                                padding: EdgeInsets.all(paddingScale * 0.2),
                                indicator: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Theme.of(context).colorScheme.primary,
                                      Theme.of(context).colorScheme.secondary,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(paddingScale * 0.5),
                                ),
                                indicatorSize: TabBarIndicatorSize.tab,
                                labelColor: Colors.white,
                                unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
                                labelStyle: GoogleFonts.poppins(
                                  fontSize: fontScale * 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                unselectedLabelStyle: GoogleFonts.poppins(
                                  fontSize: fontScale * 14,
                                  fontWeight: FontWeight.w400,
                                ),
                                tabs: [
                                  Tab(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: paddingScale,
                                        vertical: paddingScale * 0.5,
                                      ),
                                      child: Text('Live'),
                                    ),
                                  ),
                                  Tab(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: paddingScale *0.1,
                                        vertical: paddingScale * 0.5,
                                      ),
                                      child: Text('Upcoming'),
                                    ),
                                  ),
                                  Tab(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: paddingScale,
                                        vertical: paddingScale * 0.5,
                                      ),
                                      child: Text('Results'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: RefreshIndicator(
                                color: Theme.of(context).colorScheme.primary,
                                backgroundColor: Theme.of(context).colorScheme.surface,
                                onRefresh: () async {
                                  await footballProvider.refreshData();
                                },
                                child: TabBarView(
                                  physics: const NeverScrollableScrollPhysics(),
                                  children: [
                                    _buildMatchList(footballProvider.matches, 'LIVE', _searchQuery),
                                    _buildMatchList(footballProvider.matches, 'NS', _searchQuery),
                                    _buildMatchList(footballProvider.matches, 'FT', _searchQuery),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
          );
        },
      ),
    );
  }

  Widget _buildIconButton({required Widget icon, required VoidCallback onPressed}) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
        ),
        child: icon,
      ),
    );
  }

  Widget _buildLanguageMenu(double fontScale, double paddingScale, ThemeProvider themeProvider) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.language, size: fontScale * 26, color: Colors.white),
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(paddingScale * 0.6),
      ),
      itemBuilder: (BuildContext context) {
        return [
          PopupMenuItem(
            value: 'en',
            child: Row(
              children: [
                Icon(Icons.language, size: fontScale * 20, color: Theme.of(context).colorScheme.primary),
                SizedBox(width: paddingScale * 0.5),
                Text(
                  'English',
                  style: GoogleFonts.poppins(
                    fontSize: fontScale * 16,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'ar',
            child: Row(
              children: [
                Icon(Icons.language, size: fontScale * 20, color: Theme.of(context).colorScheme.primary),
                SizedBox(width: paddingScale * 0.5),
                Text(
                  'العربية',
                  style: GoogleFonts.poppins(
                    fontSize: fontScale * 16,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ];
      },
      onSelected: (String value) {
        themeProvider.setLocale(Locale(value));
      },
    );
  }

  Widget _buildMatchList(List<Match> matches, String status, String searchQuery) {
    final size = MediaQuery.of(context).size;
    final paddingScale = size.width * 0.05;
    final textScaler = MediaQuery.textScalerOf(context);
    final fontScale = textScaler.scale(1.0);

    final filteredMatches = matches.where((match) {
      final isStatusMatch = match.status == status;
      if (searchQuery.isEmpty) return isStatusMatch;
      final searchLower = searchQuery.toLowerCase();
      return isStatusMatch &&
          (match.homeTeam.toLowerCase().contains(searchLower) ||
              match.awayTeam.toLowerCase().contains(searchLower));
    }).toList();

    if (filteredMatches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sports_soccer,
              size: fontScale * 60,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            SizedBox(height: paddingScale),
            Text(
              searchQuery.isEmpty ? 'No matches found' : 'No matches match your search',
              style: GoogleFonts.poppins(
                fontSize: fontScale * 18,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: paddingScale,
          vertical: paddingScale * 0.4,
        ),
        itemCount: filteredMatches.length,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 600),
            child: SlideAnimation(
              verticalOffset: 30.0,
              child: ScaleAnimation(
                scale: 0.95,
                child: FadeInAnimation(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: paddingScale * 0.6),
                    child: Material(
                      elevation: 2,
                      borderRadius: BorderRadius.circular(paddingScale * 0.6),
                      shadowColor: Colors.black.withOpacity(0.1),
                      child: MatchCard(
                        match: filteredMatches[index],
                        index: index,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}