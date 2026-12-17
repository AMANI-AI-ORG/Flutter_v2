/// Android-only settings for the 360° head-rotation (v2) pose estimation flow.
///
/// Every field is optional; a `null` field keeps the SDK default. Colors are hex
/// strings (`#RRGGBB`, `#AARRGGBB` or a color name). Animation and drawable
/// fields are the *resource names* (without extension) of files your Android app
/// ships in `android/app/src/main/res/raw` and `res/drawable`.
///
/// The preparation screen is shown only when both [preparationMessage] and
/// [preparationAnimation] are set.
class AndroidPoseEstimationV2Settings {
  // Texts
  String? faceStraight;
  String? turnLeft;
  String? turnRight;
  String? faceNotInside;
  String? faceTooFar;
  String? holdPhoneVertically;
  String? keepRotating;
  String? alertTitle;
  String? alertDescription;
  String? alertTryAgain;

  // Colors
  String? overlayBackgroundColor;
  String? progressRingColor;
  String? progressRingTrackColor;
  String? directionArrowColor;
  String? appFontColor;
  String? alertTitleFontColor;
  String? alertDescriptionFontColor;
  String? alertTryAgainFontColor;
  String? alertBackgroundColor;

  /// Success animation duration in milliseconds (SDK default: 3000).
  int? ovalViewAnimationDuration;

  // Preparation screen
  String? preparationMessage;
  String? preparationButtonText;
  String? preparationButtonTextColor;
  String? preparationButtonBackgroundColor;
  double? preparationButtonRadius;
  String? preparationOverlayColor;
  String? preparationAnimation;
  String? preparationAnimationBackgroundColor;
  double? preparationAnimationOpacity;

  // Processing (capture) screen
  String? processingAnimation;
  String? faceGuideDrawable;
  double? processingAnimationOpacity;

  AndroidPoseEstimationV2Settings({
    this.faceStraight,
    this.turnLeft,
    this.turnRight,
    this.faceNotInside,
    this.faceTooFar,
    this.holdPhoneVertically,
    this.keepRotating,
    this.alertTitle,
    this.alertDescription,
    this.alertTryAgain,
    this.overlayBackgroundColor,
    this.progressRingColor,
    this.progressRingTrackColor,
    this.directionArrowColor,
    this.appFontColor,
    this.alertTitleFontColor,
    this.alertDescriptionFontColor,
    this.alertTryAgainFontColor,
    this.alertBackgroundColor,
    this.ovalViewAnimationDuration,
    this.preparationMessage,
    this.preparationButtonText,
    this.preparationButtonTextColor,
    this.preparationButtonBackgroundColor,
    this.preparationButtonRadius,
    this.preparationOverlayColor,
    this.preparationAnimation,
    this.preparationAnimationBackgroundColor,
    this.preparationAnimationOpacity,
    this.processingAnimation,
    this.faceGuideDrawable,
    this.processingAnimationOpacity,
  });

  Map<String, dynamic> toJson() => {
        "faceStraight": faceStraight,
        "turnLeft": turnLeft,
        "turnRight": turnRight,
        "faceNotInside": faceNotInside,
        "faceTooFar": faceTooFar,
        "holdPhoneVertically": holdPhoneVertically,
        "keepRotating": keepRotating,
        "alertTitle": alertTitle,
        "alertDescription": alertDescription,
        "alertTryAgain": alertTryAgain,
        "overlayBackgroundColor": overlayBackgroundColor,
        "progressRingColor": progressRingColor,
        "progressRingTrackColor": progressRingTrackColor,
        "directionArrowColor": directionArrowColor,
        "appFontColor": appFontColor,
        "alertTitleFontColor": alertTitleFontColor,
        "alertDescriptionFontColor": alertDescriptionFontColor,
        "alertTryAgainFontColor": alertTryAgainFontColor,
        "alertBackgroundColor": alertBackgroundColor,
        "ovalViewAnimationDuration": ovalViewAnimationDuration,
        "preparationMessage": preparationMessage,
        "preparationButtonText": preparationButtonText,
        "preparationButtonTextColor": preparationButtonTextColor,
        "preparationButtonBackgroundColor": preparationButtonBackgroundColor,
        "preparationButtonRadius": preparationButtonRadius,
        "preparationOverlayColor": preparationOverlayColor,
        "preparationAnimation": preparationAnimation,
        "preparationAnimationBackgroundColor":
            preparationAnimationBackgroundColor,
        "preparationAnimationOpacity": preparationAnimationOpacity,
        "processingAnimation": processingAnimation,
        "faceGuideDrawable": faceGuideDrawable,
        "processingAnimationOpacity": processingAnimationOpacity,
      };
}
