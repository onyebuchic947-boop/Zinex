import 'package:video_player/video_player.dart';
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
          elevation: 0,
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
  late Future<List<Map<String, dynamic>>> _titlesFuture;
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

  Future<List<Map<String, dynamic>>> _fetchTitles() async {
    final rows = await supabase.from('titles').select().limit(50);
    return rows
        .map<Map<String, dynamic>>((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  void _reload() => setState(() => _titlesFuture = _fetchTitles());

  Future<void> _refresh() async {
    final f = _fetchTitles();
    setState(() => _titlesFuture = f);
    try {
      await f;
    } catch (_) {}
  }

  String _name(Map<String, dynamic> item) =>
      (item['title'] ?? item['name'] ?? 'Untitled').toString();

  String _subtitle(Map<String, dynamic> item) =>
      (item['description'] ?? item['genre'] ?? '').toString();

  String? _imageUrl(Map<String, dynamic> item) {
    final raw = item['poster_url'] ??
        item['thumbnail_url'] ??
        item['image_url'] ??
        item['cover_url'];
    if (raw == null) return null;
    final s = raw.toString().trim();
    return s.isEmpty ? null : s;
  }

  Widget _logo() => Padding(
        padding: const EdgeInsets.all(6),
        child: Image.asset(
          'assets/image_9db191c3.jpg',
          width: 36,
          height: 36,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.movie_creation_outlined,
            color: Color(0xFFE50914),
          ),
        ),
      );

  Widget _artwork(Map<String, dynamic> item, {bool hero = false}) {
    final url = _imageUrl(item);
    if (url != null) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _fallback(hero: hero),
      );
    }
    return _fallback(hero: hero);
  }

  Widget _fallback({bool hero = false}) => Container(
        color: const Color(0xFF1C0E10),
        child: Center(
          child: Icon(
            Icons.movie_filter_rounded,
            size: hero ? 80 : 40,
            color: const Color(0xFFE50914),
          ),
        ),
      );

  void _openDetails(Map<String, dynamic> item) {
    final name = _name(item);
    final sub = _subtitle(item);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            if (sub.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(sub, style: const TextStyle(color: Colors.white70)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
                onPressed: () {
                  Navigator.pop(ctx);
                  final url = (item['video_url'] ?? '').toString().trim();
                  if (url.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('No video URL yet for $name.')),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ZollyMaxPlayerPage(title: name, videoUrl: url),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Play'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _isSearching ? null : _logo(),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                decoration: const InputDecoration(hintText: 'Search movies, series...', border: InputBorder.none),
              )
            : const Text('ZollyMax', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: () => setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) {
                _searchQuery = '';
                _searchController.clear();
              }
            }),
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _titlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final all = snapshot.data ?? [];
          final titles = _searchQuery.isEmpty
              ? all
              : all.where((i) => _name(i).toLowerCase().contains(_searchQuery)).toList();
          if (titles.isEmpty) {
            return const Center(child: Text('No titles found.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              children: [
                if (_searchQuery.isEmpty)
                  GestureDetector(
                    onTap: () => _openDetails(titles.first),
                    child: Container(
                      height: 300,
                      margin: const EdgeInsets.all(12),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _artwork(titles.first, hero: true),
                          Positioned(
                            left: 14,
                            right: 14,
                            bottom: 14,
                            child: Text(
                              _name(titles.first),
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: (_searchQuery.isEmpty && titles.length > 1) ? titles.length - 1 : titles.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => _openDetails((_searchQuery.isEmpty && titles.length > 1) ? titles[i + 1] : titles[i]),
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _artwork((_searchQuery.isEmpty && titles.length > 1) ? titles[i + 1] : titles[i]),
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 8,
                            child: Text(
                              _name((_searchQuery.isEmpty && titles.length > 1) ? titles[i + 1] : titles[i]),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class OperatorAuthPage extends StatefulWidget {
  const OperatorAuthPage({super.key});
  @override
  State<OperatorAuthPage> createState() => _OperatorAuthPageState();
}

class _OperatorAuthPageState extends State<OperatorAuthPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _status;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _status = null;
    });
    try {
      await supabase.auth.signInWithPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (mounted) setState(() => _status = 'Signed in.');
    } on AuthException catch (e) {
      if (mounted) setState(() => _status = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Operator')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: user != null
            ? Column(children: [
                Text(user.email ?? user.id),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () async {
                    await supabase.auth.signOut();
                    setState(() {});
                  },
                  child: const Text('Sign out'),
                ),
              ])
            : Column(children: [
                TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 12),
                TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                const SizedBox(height: 16),
                FilledButton(onPressed: _loading ? null : _signIn, child: const Text('Sign in')),
                if (_status != null) Text(_status!),
              ]),
      ),
    );
  }
}


class ZollyMaxPlayerPage extends StatefulWidget {
  final String title;
  final String videoUrl;
  const ZollyMaxPlayerPage({
    super.key,
    required this.title,
    required this.videoUrl,
  });

  @override
  State<ZollyMaxPlayerPage> createState() => _ZollyMaxPlayerPageState();
}

class _ZollyMaxPlayerPageState extends State<ZollyMaxPlayerPage> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _ready = true);
        _controller.play();
      }).catchError((e) {
        if (!mounted) return;
        setState(() => _error = e.toString());
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.title),
      ),
      body: Center(
        child: _error != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Playback error: $_error', textAlign: TextAlign.center),
              )
            : !_ready
                ? const CircularProgressIndicator(color: Color(0xFFE50914))
                : GestureDetector(
                    onTap: () {
                      setState(() {
                        _controller.value.isPlaying
                            ? _controller.pause()
                            : _controller.play();
                      });
                    },
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                  ),
      ),
    );
  }
}
