import 'dart:async';

import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/calender/Clendernew.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class QuestionMarkFAB extends StatefulWidget {
  const QuestionMarkFAB({Key? key}) : super(key: key);

  @override
  _QuestionMarkFABState createState() => _QuestionMarkFABState();
}

class _QuestionMarkFABState extends State<QuestionMarkFAB> {
  bool _isWhite = false; // Track the current color state
  late Timer _colorChangeTimer;

  @override
  void initState() {
    super.initState();
    _startColorChange();
  }

  // Start changing colors every 2 seconds
  void _startColorChange() {
    _colorChangeTimer = Timer.periodic(Duration(seconds: 2), (timer) {
      setState(() {
        _isWhite = !_isWhite; // Toggle between true and false
      });
    });
  }

  @override
  void dispose() {
    _colorChangeTimer.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CalendarPage()),
        );
        /*// Open the dialog when the circle is tapped
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return VideoDialog();
          },
        );*/
      },
      child: AnimatedContainer(
        duration: Duration(seconds: 2), // 2-second transition
        curve: Curves.easeInOut, // Smooth easing curve
        width: 40.0, // Width of the circle
        height: 40.0, // Height of the circle
        decoration: BoxDecoration(
          color: _isWhite ? Colors.white : ColorConstants().primaryColor,
          shape: BoxShape.circle, // Make the container circular
        ),
        child: Icon(
          Icons.calendar_month, // Question mark icon
          color: _isWhite ? ColorConstants().primaryColor : Colors.white,
          size: 20.0, // Icon size
        ),
      ),
    );
  }
}

class VideoDialog extends StatefulWidget {
  @override
  _VideoDialogState createState() => _VideoDialogState();
}

class _VideoDialogState extends State<VideoDialog> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize the video controller with your video URL
    _controller = VideoPlayerController.network(
      'https://www.example.com/your-video.mp4', // Replace with your video URL
    )..initialize().then((_) {
        // Ensure the first frame is shown when the video is ready
        setState(() {});
      });
  }

  @override
  void dispose() {
    super.dispose();
    // Dispose of the video controller when the widget is destroyed
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Video Help'),
      content: _controller.value.isInitialized
          ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
          : Center(child: CircularProgressIndicator()),
      actions: [
        TextButton(
          onPressed: () {
            // Play/Pause video when button is clicked
            setState(() {
              if (_controller.value.isPlaying) {
                _controller.pause();
              } else {
                _controller.play();
              }
            });
          },
          child: Icon(
            _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
        ),
        TextButton(
          onPressed: () {
            // Close the dialog when the user is done
            Navigator.of(context).pop();
          },
          child: Text('Close'),
        ),
      ],
    );
  }
}
