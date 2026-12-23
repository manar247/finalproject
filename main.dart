import 'package:flutter/material.dart';
import 'local_db.dart';
import 'movie.dart';
import 'tmdb_service.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MoviesApp(),
    ),
  );
}

class MoviesApp extends StatefulWidget {
  const MoviesApp({super.key});

  @override
  State<MoviesApp> createState() => _MoviesAppState();
}

class _MoviesAppState extends State<MoviesApp> {
  final LocalDb _db = LocalDb();
  final TmdbService _api = TmdbService();
  final TextEditingController _searchController = TextEditingController();

  int _currentTab = 0;
  bool _isLoading = false;
  String? _errorMessage;
  List<Movie> _apiMovies = <Movie>[];
  List<Movie> _savedMovies = <Movie>[];

  @override
  void initState() {
    super.initState();
    _loadSavedMovies();
    _fetchMovies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedMovies() async {
    try {
      final movies = await _db.getAll();
      if (mounted) {
        setState(() => _savedMovies = movies);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    }
  }

  Future<void> _fetchMovies({String query = ''}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final movies = await _api.fetchMovies(query: query);
      if (mounted) {
        setState(() => _apiMovies = movies);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveWithNote(Movie movie) async {
    final controller = TextEditingController(text: movie.note);
    final note = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(movie.title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Note (optional)'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (note == null) {
      return;
    }

    await _db.save(
      Movie(
        id: movie.id,
        title: movie.title,
        posterPath: movie.posterPath,
        rating: movie.rating,
        note: note,
      ),
    );
    await _loadSavedMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTab == 0 ? 'TMDb Movies' : 'Watchlist'),
      ),
      body: _currentTab == 0 ? _buildSearchTab() : _buildSavedTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (int index) {
          setState(() => _currentTab = index);
          if (index == 1) {
            _loadSavedMovies();
          }
        },
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.movie),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search movies...',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (String value) => _fetchMovies(query: value),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => _fetchMovies(query: _searchController.text),
              ),
            ],
          ),
        ),
        if (_isLoading) const LinearProgressIndicator(),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(_errorMessage!),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: _apiMovies.length,
            itemBuilder: (BuildContext context, int index) {
              final movie = _apiMovies[index];
              return ListTile(
                leading: movie.posterPath.isEmpty
                    ? const Icon(Icons.movie)
                    : Image.network(
                  'https://image.tmdb.org/t/p/w92${movie.posterPath}',
                  width: 46,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.movie),
                ),
                title: Text(movie.title),
                subtitle: Text('Rating: ${movie.rating}'),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark_add),
                  onPressed: () => _saveWithNote(movie),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSavedTab() {
    if (_savedMovies.isEmpty) {
      return const Center(child: Text('No saved movies'));
    }

    return ListView.builder(
      itemCount: _savedMovies.length,
      itemBuilder: (BuildContext context, int index) {
        final movie = _savedMovies[index];
        return ListTile(
          title: Text(movie.title),
          subtitle: Text(
            movie.note.isEmpty
                ? 'Rating: ${movie.rating}'
                : '${movie.note} - ${movie.rating}',
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await _db.remove(movie.id);
              await _loadSavedMovies();
            },
          ),
        );
      },
    );
  }
}