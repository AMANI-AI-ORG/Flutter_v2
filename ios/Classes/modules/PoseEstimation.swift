//
//  PoseEstimation.swift
//  flutter_amanisdk_v2
//
//  Created by Deniz Can on 14.11.2022.
//

import AmaniSDK
import Flutter
import UIKit

class PoseEstimation {
  private let poseEstimation = Amani.sharedInstance.poseEstimation()
  private lazy var module = poseEstimation.v1
  private var sdkView: SDKView!

  public func start(settings: PoseEstimationSettings, result: @escaping FlutterResult) {
    guard let vc = BridgeSecurity.topViewController() else {
      result(FlutterError(code: "30007", message: "No active view controller to present the capture UI", details: nil))
      return
    }
    module.setScreenConfig(screenConfig: [
      .appBackgroundColor: settings.appBackgroundColor,
      .appFontColor: settings.appFontColor,
      .primaryButtonBackgroundColor: settings.primaryButtonBackgroundColor,
      .primaryButtonTextColor: settings.primaryButtonTextColor,
      .ovalBorderColor: settings.ovalBorderColor,
      .ovalBorderSuccessColor: settings.ovalBorderSuccessColor,
      .poseCount: settings.poseCount,
      .mainGuideVisibility: settings.mainGuideVisibility,
      .secondaryGuideVisibility: settings.secondaryGuideVisibility,
      .buttonRadius: settings.buttonRadious,
    ])

    module.setInfoMessages(infoMessages: [
      .faceIsOk: settings.faceIsOk,
      .notInArea: settings.notInArea,
      .faceTooSmall: settings.faceTooSmall,
      .faceTooBig: settings.faceTooBig,
      .completed: settings.completed,
      .turnRight: settings.turnRight,
      .turnLeft: settings.turnLeft,
      .turnUp: settings.turnUp,
      .turnDown: settings.turnDown,
      .lookStraight: settings.lookStraight,
      .errorMessage: settings.errorMessage,
      .confirm: settings.confirm,
      .next: settings.next,
      .tryAgain: settings.tryAgain,
      .errorTitle: settings.errorTitle,
      .holdPhoneVertically: settings.holdPhoneVertically,
      .informationScreenDesc1: settings.informationScreenDesc1,
      .informationScreenDesc2: settings.informationScreenDesc2,
      .informationScreenTitle: settings.informationScreenTitle,
      .wrongPose: settings.wrongPose,
      .descriptionHeader: settings.descriptionHeader,
    ])

    if
    let mainGuideUp = settings.mainGuideUp,
    let mainGuideDown = settings.mainGuideDown,
    let mainGuideLeft = settings.mainGuideLeft,
    let mainGuideRight = settings.mainGuideRight,
    let mainGuideStraight = settings.mainGuideStraight {
      // Asset names come from Dart; a missing asset must not crash the host app.
      if let up = UIImage(named: mainGuideUp), let down = UIImage(named: mainGuideDown),
         let left = UIImage(named: mainGuideLeft), let right = UIImage(named: mainGuideRight),
         let straight = UIImage(named: mainGuideStraight) {
        module.setMainGuideImages(guideImages: [
          .mainGuideUp: up,
          .mainGuideDown: down,
          .mainGuideLeft: left,
          .mainGuideRight: right,
          .mainGuideStraight: straight,
        ])
      }
    }
    
    if
    let secondaryGuideUp = settings.secondaryGuideUp,
    let secondaryGuideDown = settings.secondaryGuideDown,
    let secondaryGuideLeft = settings.secondaryGuideLeft,
    let secondaryGuideRight = settings.secondaryGuideRight
    {
      if let up = UIImage(named: secondaryGuideUp), let down = UIImage(named: secondaryGuideDown),
         let left = UIImage(named: secondaryGuideLeft), let right = UIImage(named: secondaryGuideRight) {
        module.setSecondaryGuideImages(guideImages: [
          .secondaryGuideUp: up,
          .secondaryGuideDown: down,
          .secondaryGuideLeft: left,
          .secondaryGuideRight: right,
        ])
      }
    }

    module.setManualCropTimeout(timeout: settings.manualCropTimeout)

    do {
      let moduleView = try module.start { image in
        guard let payload = BridgeSecurity.pngResponse(image) else {
          result(FlutterError(code: "30007", message: "Captured image could not be encoded", details: nil))
          return
        }
        result(payload)
        
        DispatchQueue.main.async {
          self.sdkView.removeFromSuperview()
        }
      }
      
      guard let captureView = moduleView else {
        result(FlutterError(code: "30032", message: "The SDK did not return a capture view", details: nil))
        return
      }
      sdkView = SDKView(sdkView: captureView)
      sdkView.start(on: vc)
      sdkView.setupBackButton(on: captureView)
    } catch let err {
      result(FlutterError(code: "30007", message: err.localizedDescription, details: nil))
    }
  }

  /// Starts the ARKit/TrueDepth based v2 flow. It needs the optional
  /// `AmaniPoseEstimationV2` module to be added to the host app and activated
  /// (`AmaniPoseEstimationV2.activate()`); without it the SDK returns no view.
  public func startV2(settings: PoseEstimationV2Settings, result: @escaping FlutterResult) {
    guard let vc = BridgeSecurity.topViewController() else {
      result(FlutterError(code: "30007", message: "No active view controller to present the capture UI", details: nil))
      return
    }
    let v2 = poseEstimation.v2

    var texts: [PoseEstimationV2TextKey: String] = [:]
    func text(_ key: PoseEstimationV2TextKey, _ value: String?) { if let value { texts[key] = value } }
    text(.lookStraight, settings.lookStraight)
    text(.turnLeft, settings.turnLeft)
    text(.turnRight, settings.turnRight)
    text(.notInArea, settings.notInArea)
    text(.faceTooFar, settings.faceTooFar)
    text(.faceTooBig, settings.faceTooBig)
    text(.holdPhoneVertically, settings.holdPhoneVertically)
    text(.keepRotating, settings.keepRotating)
    text(.completed, settings.completed)
    text(.alertTitle, settings.alertTitle)
    text(.alertDescription, settings.alertDescription)
    text(.alertTryAgain, settings.alertTryAgain)
    if !texts.isEmpty { v2.setInfoMessages(infoMessages: texts) }

    var colors: [PoseEstimationV2ColorKey: String] = [:]
    func color(_ key: PoseEstimationV2ColorKey, _ value: String?) { if let value { colors[key] = value } }
    color(.appBackgroundColor, settings.appBackgroundColor)
    color(.overlayBackgroundColor, settings.overlayBackgroundColor)
    color(.progressRingColor, settings.progressRingColor)
    color(.progressRingTrackColor, settings.progressRingTrackColor)
    color(.appFontColor, settings.appFontColor)
    color(.guideAnimationBackgroundColor, settings.guideAnimationBackgroundColor)
    color(.directionArrowColor, settings.directionArrowColor)
    color(.alertTitleFontColor, settings.alertTitleFontColor)
    color(.alertDescriptionFontColor, settings.alertDescriptionFontColor)
    color(.alertTryAgainFontColor, settings.alertTryAgainFontColor)
    color(.alertBackgroundColor, settings.alertBackgroundColor)
    if !colors.isEmpty { v2.setScreenConfig(screenConfig: colors) }

    if let timeout = settings.manualCropTimeout { v2.setManualCropTimeout(timeout: timeout) }
    if let delay = settings.preparationButtonEnableDelay { v2.setPreparationButtonEnableDelay(delay) }
    if let duration = settings.ovalViewAnimationDuration { v2.setOvalViewAnimationDuration(duration) }
    if let opacity = settings.guideAnimationOpacity { v2.setGuideAnimationOpacity(CGFloat(opacity)) }

    if let message = settings.preparationMessage {
      v2.showPreparationScreen(
        message: message,
        buttonText: settings.preparationButtonText ?? "",
        buttonTextColor: settings.preparationButtonTextColor ?? "",
        buttonBackgroundColor: settings.preparationButtonBackgroundColor ?? "",
        buttonRadiusDp: CGFloat(settings.preparationButtonRadius ?? 10),
        overlayColor: settings.preparationOverlayColor ?? ""
      )
    }

    // Both the capture callback and onException can fire; reply only once.
    var replied = false
    let reply: (Any?) -> Void = { value in
      guard !replied else { return }
      replied = true
      result(value)
    }
    let dismiss: () -> Void = { [weak self] in
      DispatchQueue.main.async { self?.sdkView?.removeFromSuperview() }
    }

    v2.setOnException { exception in
      let message: String
      switch exception {
      case .trueDepthUnavailable: message = "TrueDepth camera is not available on this device"
      case .faceTrackingUnsupported: message = "ARKit face tracking is not supported on this device"
      case .cameraSessionFailure: message = "The camera session failed"
      }
      reply(FlutterError(code: "30034", message: message, details: nil))
      dismiss()
    }

    do {
      let moduleView = try v2.start { image in
        guard let payload = BridgeSecurity.pngResponse(image) else {
          reply(FlutterError(code: "30007", message: "Captured image could not be encoded", details: nil))
          dismiss()
          return
        }
        reply(payload)
        dismiss()
      }
      guard let captureView = moduleView else {
        reply(FlutterError(
          code: "30035",
          message: "PoseEstimation v2 could not start. Add the AmaniPoseEstimationV2 module to the app and call AmaniPoseEstimationV2.activate() before using it.",
          details: nil
        ))
        return
      }
      sdkView = SDKView(sdkView: captureView)
      sdkView.start(on: vc)
      sdkView.setupBackButton(on: captureView)
    } catch let err {
      reply(FlutterError(code: "30007", message: err.localizedDescription, details: nil))
    }
  }

  public func setType(type: String, result: @escaping FlutterResult) {
    module.setType(type: type)
    result(nil)
  }

  public func upload(result: @escaping FlutterResult) {
    poseEstimation.upload { isSuccess in
      result(isSuccess)
    }
  }

  /// Uploads the pose estimation images and returns {"isSuccess": Bool, "documentId": String?}.
  public func upload(result: @escaping FlutterResult, returnDocumentId: Bool) {
    guard returnDocumentId else { upload(result: result); return }
    poseEstimation.upload { (isSuccess: Bool?, documentId: String?) in
      UploadResultPayload.send(isSuccess: isSuccess, documentId: documentId, module: "PoseEstimation", to: result)
    }
  }
  
  public func setVideoRecording(enabled: Bool, result: @escaping FlutterResult) {
    module.setVideoRecording(enabled: enabled)
    result(nil)
  }
}
