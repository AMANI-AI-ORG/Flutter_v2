import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_amanisdk/amani_sdk.dart';
import 'package:flutter_amanisdk/common/models/android/pose_estimation_settings.dart';
import 'package:flutter_amanisdk/common/models/android/pose_estimation_v2_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/pose_estimation_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/pose_estimation_v2_settings.dart';
import 'package:flutter_amanisdk_example/screens/confim.dart';

/// Pose estimation v2 (360° head rotation) demo.
///
/// iOS needs the `AmaniPoseEstimationV2` pod plus `AmaniPoseEstimationV2.activate()`.
/// Android needs nothing extra; Lottie animations / drawables are optional resources
/// referenced by name from `res/raw` / `res/drawable`.
class PoseEstimationV2Screen extends StatefulWidget {
  const PoseEstimationV2Screen({Key? key}) : super(key: key);

  @override
  State<PoseEstimationV2Screen> createState() => _PoseEstimationV2ScreenState();
}

class _PoseEstimationV2ScreenState extends State<PoseEstimationV2Screen> {
  final _amaniPoseEstimation = AmaniSDK().getPoseEstimation();
  String? _error;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _initSDK();
  }

  Future<void> _initSDK() async {
    await _amaniPoseEstimation.setType("XXX_SE_0");
    await _amaniPoseEstimation.setVideoRecording(true);
  }

  // Unused by v2, but `start` still requires them.
  final _androidSettings = AndroidPoseEstimationSettings();
  final _iosV1Settings = IOSPoseEstimationSettings();

  final _androidV2Settings = AndroidPoseEstimationV2Settings(
    faceStraight: "Look straight at the camera",
    turnLeft: "Turn your head left",
    turnRight: "Turn your head right",
    faceNotInside: "Place your face inside the circle",
    faceTooFar: "Move closer",
    holdPhoneVertically: "Hold your phone upright",
    keepRotating: "Keep rotating",
    alertTitle: "Verification failed",
    alertDescription: "Please try again",
    alertTryAgain: "Try again",
    progressRingColor: "#34C759",
    overlayBackgroundColor: "#CC000000",
    appFontColor: "#FFFFFF",
    // Optional: ship e.g. res/raw/head_rotation_demo.json and set
    // preparationMessage + preparationAnimation: "head_rotation_demo"
    // to show the preparation screen.
  );

  final _iosV2Settings = IOSPoseEstimationV2Settings(
    lookStraight: "Look straight",
    turnLeft: "Turn left",
    turnRight: "Turn right",
    notInArea: "Align your face with the circle",
    faceTooFar: "Move closer",
    faceTooBig: "Move back",
    holdPhoneVertically: "Hold the phone straight",
    keepRotating: "Keep rotating",
    completed: "Verification completed",
    alertTitle: "Verification failed",
    alertDescription: "Please try again",
    alertTryAgain: "Try again",
    progressRingColor: "00ff00",
    manualCropTimeout: 30,
    preparationMessage: "Keep your face inside the circle and slowly turn your head",
    preparationButtonText: "Start",
    preparationButtonTextColor: "000000",
    preparationButtonBackgroundColor: "ffffff",
    preparationButtonRadius: 10,
    preparationOverlayColor: "000000",
  );

  Future<void> _start() async {
    setState(() {
      _error = null;
      _running = true;
    });
    try {
      final imageData = await _amaniPoseEstimation.start(
        androidSettings: _androidSettings,
        iosSettings: _iosV1Settings,
        iosVersion: PoseEstimationVersion.v2,
        iosV2Settings: _iosV2Settings,
        androidVersion: PoseEstimationVersion.v2,
        androidV2Settings: _androidV2Settings,
      );
      if (!mounted) return;
      Navigator.pushNamed(context, ConfirmScreenState.routeName,
          arguments:
              ConfirmArguments(source: "poseEstimation", imageData: imageData));
    } on PlatformException catch (e) {
      if (mounted) setState(() => _error = '${e.code}: ${e.message}');
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Pose estimation v2"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            OutlinedButton(
              onPressed: _running ? null : _start,
              child: const Text('Start Pose Estimation v2'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red)),
            ],
          ]),
        ),
      ),
    );
  }
}
