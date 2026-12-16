//
//  PoseEstimationV2Settings.swift
//
//  Settings for the ARKit/TrueDepth based PoseEstimation v2 flow. Every value
//  is optional; a missing value keeps the SDK default.
//

struct PoseEstimationV2Settings: Codable {
  // info messages
  var lookStraight: String?
  var turnLeft: String?
  var turnRight: String?
  var notInArea: String?
  var faceTooFar: String?
  var faceTooBig: String?
  var holdPhoneVertically: String?
  var keepRotating: String?
  var completed: String?
  var alertTitle: String?
  var alertDescription: String?
  var alertTryAgain: String?

  // screen colors
  var appBackgroundColor: String?
  var overlayBackgroundColor: String?
  var progressRingColor: String?
  var progressRingTrackColor: String?
  var appFontColor: String?
  var guideAnimationBackgroundColor: String?
  var directionArrowColor: String?
  var alertTitleFontColor: String?
  var alertDescriptionFontColor: String?
  var alertTryAgainFontColor: String?
  var alertBackgroundColor: String?

  // behaviour
  var manualCropTimeout: Int?
  var preparationButtonEnableDelay: Double?
  var ovalViewAnimationDuration: Double?
  var guideAnimationOpacity: Double?

  // preparation screen, shown only when `preparationMessage` is set
  var preparationMessage: String?
  var preparationButtonText: String?
  var preparationButtonTextColor: String?
  var preparationButtonBackgroundColor: String?
  var preparationButtonRadius: Double?
  var preparationOverlayColor: String?
}
