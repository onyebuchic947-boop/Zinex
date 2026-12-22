import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://czcxzmaeiimxnruzeyux.supabase.co',
    publishableKey: 'sb_publishable_a4SAFF_6lziRCBBd2YU00Q_3caI7aUC',
  );

  runApp(const ZollyMaxApp());
}

final supabase = Supabase.instance.client;

class ZollyMaxApp extends StatelessWidget {
  const ZollyMaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZollyMax',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE50914),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0B0B),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0B0B),
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF181818),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1C1C1C),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      home: const TitlesCatalogPage(),
    );
  }
}

class TitlesCatalogPage extends StatefulWidget {
  const TitlesCatalogPage({super.key});

  @override
  State<TitlesCatalogPage> createState() => _TitlesCatalogPageState();
}

class _TitlesCatalogPageState extends State<TitlesCatalogPage> {
  late Future<List>> _titlesFuture;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _titlesFuture = _fetchTitles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List>> _fetchTitles() async {
    final rows = await supabase.from('titles').select().limit(50);
    return rows
        .map>((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  void _reload() => setState(() => _titlesFuture = _fetchTitles());

  Future<void> _refresh() async {
    final future = _fetchTitles();
    setState(() => _titlesFuture = future);
    try {
      await future;
    } catch (_) {}
  }

  String _titleName(Map<String, dynamic> item) =>
      (item['title'] ?? item['name'] ?? 'Untitled').toString();

  String _titleSubtitle(Map<String, dynamic> item) =>
      (item['description'] ?? item['genre'] ?? item['id'] ?? '').toString();

  String? _titleImageUrl(Map<String, dynamic> item) {
    final raw = item['poster_url'] ??
        item['thumbnail_url'] ??
        item['image_url'] ??
        item['cover_url'];
    if (raw == null) return null;
    final url = raw.toString().trim();
    return url.isEmpty ? null : url;
  }

  void _showTitleDetails(Map<String, dynamic> item) {
    final name = _titleName(item);
    final subtitle = _titleSubtitle(item);
    final genre = (item['genre'] ?? '').toString();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.movie, color: Color(0xFFE50914), size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (genre.isNotEmpty) ...[
                const SizedBox(height: 8),
                Chip(
                  label: Text(genre),
                  backgroundColor: const Color(0xFF3A1518),
                ),
              ],
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE50914),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Playing $name...')),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    'Play',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Image.asset(
        'assets/image_9db191c3.jpg',
        width: 36,
        height: 36,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.movie_creation_outlined,
          size: 30,
          color: Color(0xFFE50914),
        ),
      ),
    );
  }

  Widget _buildPosterArtwork(Map<String, dynamic> item, {bool isHero = false}) {
    final imageUrl = _titleImageUrl(item);
    if (imageUrl != null) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildFallbackArtwork(isHero: isHero),
      );
    }
    return _buildFallbackArtwork(isHero: isHero);
  }

  Widget _buildFallbackArtwork({bool isHero = false}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A0D12), Color(0xFF1D0C0E), Color(0xFF0E0E0E)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.movie_filter_rounded,
          size: isHero ? 88 : 44,
          color: const Color(0xFFE50914).withValues(alpha: 0.45),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(Map<String, dynamic> item) {
    final name = _titleName(item);
    final subtitle = _titleSubtitle(item);

    return GestureDetector(
      onTap: () => _showTitleDetails(item),
      child: Container(
        height: 340,
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 18),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildPosterArtwork(item, isHero: true),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.35),
                    Colors.black.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE50914),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'FEATURED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE50914),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Playing $name...')),
                            );
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text(
                            'Play',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          onPressed: () => _showTitleDetails(item),
                          icon: const Icon(Icons.info_outline),
                          label: const Text('Info'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPosterCard(Map<String, dynamic> item, {double width = 132}) {
    final name = _titleName(item);

    return GestureDetector(
      onTap: () => _showTitleDetails(item),
      child: SizedBox(
        width: width,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPosterArtwork(item),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _isSearching ? null : _buildLogo(),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim().toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Search movies, series...',
                  border: InputBorder.none,
                  filled: false,
                ),
              )
            : const Text(
                'ZollyMax',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 0.4,
                ),
              ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            tooltip: _isSearching ? 'Close search' : 'Search catalog',
          ),
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh catalog',
          ),
        ],
      ),
      body: FutureBuilder<List>>(
        future: _titlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 100),
                const Icon(Icons.cloud_off_outlined,
                    size: 55, color: Colors.redAccent),
                const SizedBox(height: 16),
                const Text(
                  'Could not load titles from Supabase.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Center(
                  child: FilledButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ),
              ],
            );
          }

          final allTitles = snapshot.data ?? [];
          final titles = _searchQuery.isEmpty
              ? allTitles
              : allTitles.where((item) {
                  final name = _titleName(item).toLowerCase();
                  final subtitle = _titleSubtitle(item).toLowerCase();
                  final genre = (item['genre'] ?? '').toString().toLowerCase();
                  return name.contains(_searchQuery) ||
                      subtitle.contains(_searchQuery) ||
                      genre.contains(_searchQuery);
                }).toList();

          if (titles.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 140),
                Icon(
                  _searchQuery.isEmpty
                      ? Icons.video_library_outlined
                      : Icons.search_off,
                  size: 65,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    _searchQuery.isEmpty
                        ? 'No titles in Supabase yet.'
                        : 'No results for "$_searchQuery"',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh catalog'),
                  ),
                ),
              ],
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (_searchQuery.isEmpty) _buildHeroBanner(titles.first),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Text(
                    _searchQuery.isEmpty ? 'Trending Now' : 'Search Results',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_searchQuery.isEmpty)
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      itemCount: titles.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) =>
                          _buildPosterCard(titles[index]),
                    ),
                  ),
                if (_searchQuery.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(14, 18, 14, 8),
                    child: Text(
                      'All Titles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                GridView.builder(
                  shrinkWrap: true,
                  physic
