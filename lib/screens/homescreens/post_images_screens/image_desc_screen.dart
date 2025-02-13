import 'package:contxt/models/img_post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../controllers/auth/auth_provider.dart';
import '../../../models/user_model.dart';

class FullScreenImage extends ConsumerStatefulWidget {
  static const routeName = '/full-screen-image';
  final ImgPostModel post;

  const FullScreenImage({super.key, required this.post});

  @override
  ConsumerState<FullScreenImage> createState() => _FullScreenImageState();
}

class _FullScreenImageState extends ConsumerState<FullScreenImage>
    with SingleTickerProviderStateMixin {
  late TransformationController imgZomController;
  late AnimationController imgAnimController;
  Animation<Matrix4>? animation;
  double opacity = 0.0;
  bool isInfo = false;
  late Contxtuser? upldrData;

  @override
  void initState() {
    super.initState();
    imgZomController = TransformationController();
    imgAnimController = AnimationController(
        vsync: this, duration: const Duration(microseconds: 200))
      ..addListener(() => imgZomController.value = animation!.value);
    initalizer();
  }

  void initalizer() async {
    upldrData = await ref
        .read(authRepositoryProvider)
        .getotherUserData(widget.post.uplodrId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image'),
      ),
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(opacity), BlendMode.darken),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InteractiveViewer(
                        transformationController: imgZomController,
                        clipBehavior: Clip.none,
                        panEnabled: false,
                        minScale: 1,
                        maxScale: 4,
                        onInteractionEnd: (details) {
                          resetAnimation();
                        },
                        child: AspectRatio(
                            aspectRatio: 1,
                            child: Image.network(widget.post.imgPostUrl))),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(widget.post.imgPostDesc[0]),
                    ),
                  ],
                ),
              ),
            ),
            if (isInfo) _capDetails(widget.post.imgPostDesc),
            if (!isInfo)
              Positioned(
                bottom: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(size: 30, color: Colors.white, Icons.info),
                  onPressed: () {
                    setState(() {
                      opacity = 0.7;
                      isInfo = true;
                    });
                  },
                ),
              ),
            if (isInfo)
              Positioned(
                bottom: 16,
                left: 16,
                child: TextButton(
                  child: const Text(
                    'Close',
                    style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    setState(() {
                      opacity = 0.0;
                      isInfo = false;
                    });
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _capDetails(List vdoDesc) {
    return upldrData == null
        ? const Center(child: Text('Detials fetch failed'))
        : Center(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(
                            upldrData!.profilePic,
                          ), // Replace with actual image URL
                        ),
                        title: Text(upldrData!.usrName),
                        subtitle: Text(timeago
                            .format(DateTime.parse(widget.post.uplodedTime))),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.share),
                              onPressed: () {
                                // Implement share functionality
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.thumb_up),
                              onPressed: () {
                                // Implement like functionality
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.question_answer),
                              onPressed: () {
                                // Implement ask functionality
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: vdoDesc.map((captn) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              captn,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 20),
                              softWrap: true,
                              maxLines: null,
                              overflow: TextOverflow.visible,
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          );
  }

  void resetAnimation() {
    animation = Matrix4Tween(
      begin: imgZomController.value,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(parent: imgAnimController, curve: Curves.ease));
    imgAnimController.forward();
  }
}
