import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(MusicApp());
}

class Song {
  final String title;
  final String artist;
  final String path;
  bool isFavorite;

  Song({
    required this.title,
    required this.artist,
    required this.path,
    this.isFavorite = false,
  });
}

class MusicApp extends StatefulWidget {
  @override
  _MusicAppState createState() => _MusicAppState();
}

class _MusicAppState extends State<MusicApp> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Song? _currentSong;
  bool _isPlaying = false;
  int _selectedIndex = 0;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  final List<Song> _songs = [
    Song(title: "Song One", artist: "Artist A", path: "assets/song1.mp3"),
    Song(title: "Song Two", artist: "Artist B", path: "assets/song2.mp3"),
    Song(title: "Song Three", artist: "Artist C", path: "assets/song3.mp3"),
    Song(title: "Song Four", artist: "Artist D", path: "assets/song4.mp3"),
    Song(title: "Song Five", artist: "Artist E", path: "assets/song5.mp3"),
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer.onDurationChanged.listen((d) {
      setState(() => _duration = d);
    });
    _audioPlayer.onPositionChanged.listen((p) {
      setState(() => _position = p);
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    });
  }

  void _toggleFavorite(Song song) {
    setState(() {
      song.isFavorite = !song.isFavorite;
    });
  }

  void _playPause(Song song) async {
    if (_currentSong != null && _currentSong == song && _isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(song.path.replaceFirst("assets/", "")));
      setState(() {
        _currentSong = song;
        _isPlaying = true;
      });
    }
  }

  void _stop() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
      _currentSong = null;
      _position = Duration.zero;
    });
  }

  List<Song> get _favorites => _songs.where((s) => s.isFavorite).toList();

  Widget _buildSongList(List<Song> songs) {
    return ListView.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        final isCurrent = song == _currentSong && _isPlaying;

        return ListTile(
          leading: IconButton(
            icon: Icon(isCurrent ? Icons.pause_circle : Icons.play_circle),
            onPressed: () => _playPause(song),
          ),
          title: Text(song.title, style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(song.artist),
          trailing: IconButton(
            icon: Icon(
              song.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: song.isFavorite ? Colors.red : null,
            ),
            onPressed: () => _toggleFavorite(song),
          ),
        );
      },
    );
  }

  Widget _buildMiniPlayer() {
    if (_currentSong == null) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade100,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.music_note, color: Colors.deepPurple),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentSong!.title,
                      style: TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _currentSong!.artist,
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () => _playPause(_currentSong!),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: _stop,
              ),
            ],
          ),
          Row(
            children: [
              Text(_formatTime(_position), style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  min: 0,
                  max: _duration.inSeconds.toDouble(),
                  value: _position.inSeconds.toDouble().clamp(0, _duration.inSeconds.toDouble()),
                  onChanged: (value) async {
                    final newPosition = Duration(seconds: value.toInt());
                    await _audioPlayer.seek(newPosition);
                  },
                  activeColor: Colors.deepPurple,
                  inactiveColor: Colors.deepPurple.shade200,
                ),
              ),
              Text(_formatTime(_duration), style: TextStyle(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildSongList(_songs),
      _buildSongList(_favorites),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: Text("College Music Player"),
          backgroundColor: Colors.deepPurple,
        ),
        body: Column(
          children: [
            Expanded(child: pages[_selectedIndex]),
            _buildMiniPlayer(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.library_music), label: "All Songs"),
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Favorites"),
          ],
        ),
      ),
    );
  }
}
