/// Which pose estimation flow [PoseEstimation.start] runs on a platform.
///
/// [v1] is the classic discrete-pose flow. [v2] is the continuous 360° head
/// rotation flow. On iOS it is ARKit/TrueDepth based and lives in the optional
/// `AmaniPoseEstimationV2` module, which the host app must add to its Podfile
/// and activate (see the README).
enum PoseEstimationVersion { v1, v2 }

/// iOS-only settings for [PoseEstimationVersion.v2].
///
/// Every field is optional; a `null` field keeps the SDK default. Colors are hex
/// strings (e.g. `"ffffff"`), durations are in seconds.
class IOSPoseEstimationV2Settings {
  // Info messages
  String? lookStraight;
  String? turnLeft;
  String? turnRight;
  String? notInArea;
  String? faceTooFar;
  String? faceTooBig;
  String? holdPhoneVertically;
  String? keepRotating;
  String? completed;
  String? alertTitle;
  String? alertDescription;
  String? alertTryAgain;

  // Screen colors
  String? appBackgroundColor;
  String? overlayBackgroundColor;
  String? progressRingColor;
  String? progressRingTrackColor;
  String? appFontColor;
  String? guideAnimationBackgroundColor;
  String? directionArrowColor;
  String? alertTitleFontColor;
  String? alertDescriptionFontColor;
  String? alertTryAgainFontColor;
  String? alertBackgroundColor;

  // Behaviour
  int? manualCropTimeout;
  double? preparationButtonEnableDelay;
  double? ovalViewAnimationDuration;
  double? guideAnimationOpacity;

  // Preparation screen (shown only when [preparationMessage] is set)
  String? preparationMessage;
  String? preparationButtonText;
  String? preparationButtonTextColor;
  String? preparationButtonBackgroundColor;
  double? preparationButtonRadius;
  String? preparationOverlayColor;

  IOSPoseEstimationV2Settings({
    this.lookStraight,
    this.turnLeft,
    this.turnRight,
    this.notInArea,
    this.faceTooFar,
    this.faceTooBig,
    this.holdPhoneVertically,
    this.keepRotating,
    this.completed,
    this.alertTitle,
    this.alertDescription,
    this.alertTryAgain,
    this.appBackgroundColor,
    this.overlayBackgroundColor,
    this.progressRingColor,
    this.progressRingTrackColor,
    this.appFontColor,
    this.guideAnimationBackgroundColor,
    this.directionArrowColor,
    this.alertTitleFontColor,
    this.alertDescriptionFontColor,
    this.alertTryAgainFontColor,
    this.alertBackgroundColor,
    this.manualCropTimeout,
    this.preparationButtonEnableDelay,
    this.ovalViewAnimationDuration,
    this.guideAnimationOpacity,
    this.preparationMessage,
    this.preparationButtonText,
    this.preparationButtonTextColor,
    this.preparationButtonBackgroundColor,
    this.preparationButtonRadius,
    this.preparationOverlayColor,
  });

  Map<String, dynamic> toJson() => {
        "lookStraight": lookStraight,
        "turnLeft": turnLeft,
        "turnRight": turnRight,
        "notInArea": notInArea,
        "faceTooFar": faceTooFar,
        "faceTooBig": faceTooBig,
        "holdPhoneVertically": holdPhoneVertically,
        "keepRotating": keepRotating,
        "completed": completed,
        "alertTitle": alertTitle,
        "alertDescription": alertDescription,
        "alertTryAgain": alertTryAgain,
        "appBackgroundColor": appBackgroundColor,
        "overlayBackgroundColor": overlayBackgroundColor,
        "progressRingColor": progressRingColor,
        "progressRingTrackColor": progressRingTrackColor,
        "appFontColor": appFontColor,
        "guideAnimationBackgroundColor": guideAnimationBackgroundColor,
        "directionArrowColor": directionArrowColor,
        "alertTitleFontColor": alertTitleFontColor,
        "alertDescriptionFontColor": alertDescriptionFontColor,
        "alertTryAgainFontColor": alertTryAgainFontColor,
        "alertBackgroundColor": alertBackgroundColor,
        "manualCropTimeout": manualCropTimeout,
        "preparationButtonEnableDelay": preparationButtonEnableDelay,
        "ovalViewAnimationDuration": ovalViewAnimationDuration,
        "guideAnimationOpacity": guideAnimationOpacity,
        "preparationMessage": preparationMessage,
        "preparationButtonText": preparationButtonText,
        "preparationButtonTextColor": preparationButtonTextColor,
        "preparationButtonBackgroundColor": preparationButtonBackgroundColor,
        "preparationButtonRadius": preparationButtonRadius,
        "preparationOverlayColor": preparationOverlayColor,
      };
}
