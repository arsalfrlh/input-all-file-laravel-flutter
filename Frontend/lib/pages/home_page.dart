import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:toko/models/files.dart';
import 'package:toko/services/api_service.dart';
import 'package:video_player/video_player.dart';

// install libarary video "flutter pub add video_player"
// https://pub.dev/packages/video_player

// install library audio "audioplayers"
// https://pub.dev/packages/audioplayers

// install library open file "flutter pub add open_filex"
// https://pub.dev/packages/open_filex

// install library path profider "flutter pub add path_provider"
// https://pub.dev/packages/path_provider

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService apiService = ApiService();
  List<Files> fileList = [];
  bool isLoading = false;
  late VideoPlayerController videoController;
  final player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    fetchFile();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchFile()async{
    setState(() {
      isLoading = true;
    });
    fileList = await apiService.getAllFile();
    await fetchVideo(fileList[1]);
    setState(() {
      isLoading = false;
    });
  }

  Future<void> fetchVideo(Files file)async{
    videoController = VideoPlayerController.networkUrl(
      Uri.parse(file.urlFile))..initialize().then((_) {
     setState(() {});

    //  videoController.addListener((){
    //   if(videoController.value.position >= videoController.value.duration){
    //     videoController.pause();
    //     videoController.seekTo(Duration.zero);
    //   }
    //  });
     
    });
  }

  void playAudio(Files file)async{
    await player.play(UrlSource(file.urlFile));
  }

  void stopAudio()async{
    await player.stop();
  }

  void openFile(BuildContext context, Files file)async{
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(),));

    final responseFile = await apiService.downloadFile(file);
    Navigator.of(context, rootNavigator: true).pop();
    await OpenFilex.open(responseFile.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home Page"), backgroundColor: Colors.blue,),
      body: RefreshIndicator(
        onRefresh: fetchFile,
        child: isLoading
        ? Center(child: CircularProgressIndicator(),)
        : Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            BigCardImage(file: fileList[0]),
            SizedBox(height: 10,),
            BigCardVideo(
              videoPlayerController: videoController,
              onPlay: (){
                videoController.value.isPlaying
                ? videoController.pause()
                : videoController.play();
              },),
              SizedBox(height: 10,),
              AudioCard(onPlay: () => playAudio(fileList[2]), onStop: stopAudio,),
              SizedBox(height: 10,),
              OpenFile(file: fileList[3], onOpen: () => openFile(context, fileList[3])),
              OpenFile(file: fileList[4], onOpen: () => openFile(context, fileList[4])),
              OpenFile(file: fileList[5], onOpen: () => openFile(context, fileList[5]))
          ],
        ),
      )
    );
  }
}

class BigCardImage extends StatelessWidget {
  const BigCardImage({
    super.key,
    required this.file,
  });

  final Files file;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: CachedNetworkImage(
          imageUrl: "http://192.168.1.245:8000/file/${file.urlFile}",
          fit: BoxFit.cover,
          width: 120,
          height: 120,
          errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 120,),
        ),
      )
    );
  }
}

class BigCardVideo extends StatelessWidget {
  const BigCardVideo({
    required this.videoPlayerController,
    required this.onPlay,
  });

  final VideoPlayerController videoPlayerController;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: videoPlayerController.value.isInitialized
            ? AspectRatio(
              aspectRatio: videoPlayerController.value.aspectRatio,
              child: VideoPlayer(videoPlayerController),
            )
            : Text("Video Sedang dimuat")
          ),
          SizedBox(height: 5,),
          IconButton(onPressed: onPlay, icon: Icon(videoPlayerController.value.isPlaying ? Icons.pause : Icons.play_arrow))
        ],
      )
    );
  }
}

class AudioCard extends StatelessWidget {
  final VoidCallback onPlay, onStop;
  const AudioCard({required this.onPlay, required this.onStop});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.55,
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0 * 0.75,
        vertical: 16.0 / 2.5,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color(0xFF00BF6D).withOpacity(1),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onPlay,
            icon: Icon(Icons.play_arrow),
            color: Colors.white,
          ),
          IconButton(
            onPressed: onStop,
            icon: Icon(Icons.pause),
            color: Colors.white,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0 / 2),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: double.infinity,
                    height: 2,
                    color: const Color(0xFF00BF6D).withOpacity(0.4),
                  ),
                  Positioned(
                    left: 0,
                    child: Container(
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00BF6D),
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          Text(
            "0.37",
            style: TextStyle(
                fontSize: 12, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class OpenFile extends StatelessWidget {
  const OpenFile({
    required this.file,
    required this.onOpen
  });
  
  final Files file;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFFF7643),
          padding: const EdgeInsets.all(20),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: const Color(0xFFF5F6F9),
        ),
        onPressed: onOpen,
        child: Row(
          children: [
            Icon(Icons.file_open, size: 22,),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                file.namaOriginal,
                style: const TextStyle(
                  color: Color(0xFF757575),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}