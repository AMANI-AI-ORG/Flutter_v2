import 'package:flutter_amanisdk/common/models/upload_result.dart';
import 'dart:typed_data';
import 'package:flutter_amanisdk/common/models/android/pose_estimation_settings.dart';
import 'package:flutter_amanisdk/common/models/android/pose_estimation_v2_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/pose_estimation_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/pose_estimation_v2_settings.dart';
import 'package:flutter_amanisdk/flutter_amanisdk_method_channel.dart';

class PoseEstimation {
  final MethodChannelAmaniSDK _methodChannel;

  PoseEstimation(this._methodChannel);

  /// Starts the pose estimation capture and returns the captured image.
  ///
  /// [iosVersion] / [androidVersion] pick the flow per platform:
  /// [PoseEstimationVersion.v1] (default, uses [iosSettings] / [androidSettings])
  /// or [PoseEstimationVersion.v2] (uses [iosV2Settings] / [androidV2Settings]).
  /// On iOS, v2 needs the optional `AmaniPoseEstimationV2` module added to the
  /// host app and activated, otherwise this throws.
  Future<Uint8List> start(
      {required IOSPoseEstimationSettings iosSettings,
      required AndroidPoseEstimationSettings androidSettings,
      PoseEstimationVersion iosVersion = PoseEstimationVersion.v1,
      IOSPoseEstimationV2Settings? iosV2Settings,
      PoseEstimationVersion androidVersion = PoseEstimationVersion.v1,
      AndroidPoseEstimationV2Settings? androidV2Settings}) async {
    try {
      final dynamic imageData = await _methodChannel.startPoseEstimation(
          iosPoseEstimationSettings: iosSettings,
          androidPoseEstimationSettings: androidSettings,
          iosVersion: iosVersion,
          iosPoseEstimationV2Settings: iosV2Settings,
          androidVersion: androidVersion,
          androidPoseEstimationV2Settings: androidV2Settings);
      if (imageData != null) {
        return imageData as Uint8List;
      } else {
        throw Exception(
            "[AmaniSDK] no image returned from poseEstimation module");
      }
    } catch (err) {
      rethrow;
    }
  }

  /// Uploads the pose estimation images and returns `true` when the upload succeeds.
  ///
  /// Pass [onResult] to also receive the `documentId` of the document the
  /// upload created:
  ///
  /// ```dart
  /// final isSuccess = await poseEstimation.upload(
  ///   onResult: (isSuccess, documentId) {
  ///     print('Upload finished: $isSuccess, documentId: $documentId');
  ///   },
  /// );
  /// ```
  Future<bool> upload({UploadResultCallback? onResult}) async {
    if (onResult == null) {
      return await _methodChannel.uploadPoseEstimation();
    }
    final response = await _methodChannel.invokeUpload('uploadPoseEstimation');
    return _methodChannel.deliverUploadResult(response, onResult);
  }

  Future<void> setType(String type) async {
    await _methodChannel.setPoseEstimationType(type);
  }

  Future<bool> androidBackButtonHandle() async {
    return await _methodChannel.androidPoseEstimationBackPressHandle();
  }

  Future<void> setVideoRecording(bool enabled) async {
    await _methodChannel.setPoseEstimationVideoRecording(enabled);
  }
}
