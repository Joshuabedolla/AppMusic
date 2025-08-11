import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import "package:just_audio_background/just_audio_background.dart";
import 'package:audio_waveforms/audio_waveforms.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.audio.channel',
    androidNotificationChannelName: 'Reproductor de Música',
    androidNotificationOngoing: true,
  );

  runApp(MyMusicApp());
}

class MyMusicApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reproductor de Música Premium',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.green,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      home: MusicPlayerScreen(),
    );
  }
}

class Song {
  final String title;
  final String artist;
  final String path;
  final String? coverAsset;

  Song({
    required this.title,
    required this.artist,
    required this.path,
    this.coverAsset,
  });
}

class MusicPlayerScreen extends StatefulWidget {
  @override
  _MusicPlayerScreenState createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  final RecorderController _recorderController = RecorderController();
  late AnimationController _rotationController;
  int _currentIndex = 0;
  bool isPlaying = false;

  List<Song> _playlist = [
    Song(
      title: "KETU TeCRE",
      artist: "Bad Bunny",
      path: "assets/audio/08 Bad Bunny - KETU TeCRE.mp3",
      coverAsset: "assets/images/debi-tirar-mas-fotos.jpg",
    ),
    Song(
      title: "Museo",
      artist: "Rauw Alejandro",
      path: "assets/audio/01-Rauw-Alejandro-Museo.mp3",
      coverAsset: "assets/images/trap-cake-vol.2-a8e91cd2.jpg",
    ),
    Song(
      title: "La Inocente",
      artist: "Mora Ft. Feid",
      path: "assets/audio/Bad-Bunny-DtMF-(HipHopKit.com).mp3",
      coverAsset: "assets/images/Microdosis.jpg",
    ),
    Song(
      title: "DtMF",
      artist: "Bad Bunny",
      path: "assets/audio/08 Bad Bunny - KETU TeCRE.mp3",
      coverAsset: "assets/images/debi-tirar-mas-fotos.jpg",
    ),
    Song(
      title: "Amar de Nuevo",
      artist: "Rauw Alejandro",
      path: "assets/audio/Rauw Alejandro - Amar De Nuevo.mp3",
      coverAsset: "assets/images/cosa-nuestra-342f0e18.jpg",
    ),
    Song(
      title: "Memorias",
      artist: "Mora Ft. Jhay Cortez",
      path: "assets/audio/Mora Ft. Jhay Cortez - Memorias.mp3",
      coverAsset: "assets/images/Microdosis.jpg",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
          ..repeat();
    _loadSong(_currentIndex);
  }

  Future<void> _loadSong(int index) async {
    try {
      final song = _playlist[index];

      final source = AudioSource.asset(
        song.path,
        tag: MediaItem(
          id: song.path,
          album: "Mi Playlist Local",
          title: song.title,
          artist: song.artist,
          artUri: song.coverAsset != null
              ? Uri.parse(song.coverAsset!)
              : null,
        ),
      );

      await _player.setAudioSource(source);
      setState(() {
        _currentIndex = index;
      });
    } catch (e) {
      print("Error al cargar canción: $e");
    }
  }

  void _togglePlayPause() {
    if (isPlaying) {
      _player.pause();
      _rotationController.stop();
    } else {
      _player.play();
      _rotationController.repeat();
    }
    setState(() {
      isPlaying = !isPlaying;
    });
  }

  void _nextSong() {
    if (_currentIndex < _playlist.length - 1) {
      _loadSong(_currentIndex + 1);
      _player.play();
      _rotationController.repeat();
      setState(() => isPlaying = true);
    }
  }

  void _previousSong() {
    if (_currentIndex > 0) {
      _loadSong(_currentIndex - 1);
      _player.play();
      _rotationController.repeat();
      setState(() => isPlaying = true);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _rotationController.dispose();
    _recorderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = _playlist[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text("🎶 Mi Reproductor Premium"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotationTransition(
            turns: _rotationController,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(200),
              child: currentSong.coverAsset != null
                  ? Image.asset(
                      currentSong.coverAsset!,
                      width: 250,
                      height: 250,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.music_note, size: 100, color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            currentSong.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            currentSong.artist,
            style: TextStyle(fontSize: 16, color: Colors.grey[400]),
          ),
          const SizedBox(height: 30),
          AudioWaveforms(
            enableGesture: false,
            size: const Size(double.infinity, 70.0),
            recorderController: _recorderController,
            waveStyle: const WaveStyle(
              waveColor: Colors.green,
              extendWaveform: true,
              showMiddleLine: false,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                iconSize: 40,
                onPressed: _previousSong,
              ),
              IconButton(
                icon: Icon(
                  isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  color: Colors.green,
                ),
                iconSize: 64,
                onPressed: _togglePlayPause,
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, color: Colors.white),
                iconSize: 40,
                onPressed: _nextSong,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
