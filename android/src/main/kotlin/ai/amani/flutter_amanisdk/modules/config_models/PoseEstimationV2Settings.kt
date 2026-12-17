package ai.amani.flutter_amanisdk.modules.config_models

import ai.amani.flutter_amanisdk.modules.JSONConvertable

/**
 * Settings for the Android pose estimation v2 (360° head rotation) flow.
 * Every value is optional; a missing value keeps the SDK default. Colors are hex
 * strings (`#RRGGBB`, `#AARRGGBB` or a color name). Animations / drawables are the
 * *resource names* (without extension) of files the host app ships in `res/raw` and
 * `res/drawable`.
 */
class PoseEstimationV2Settings(
    // texts
    val faceStraight: String? = null,
    val turnLeft: String? = null,
    val turnRight: String? = null,
    val faceNotInside: String? = null,
    val faceTooFar: String? = null,
    val holdPhoneVertically: String? = null,
    val keepRotating: String? = null,
    val alertTitle: String? = null,
    val alertDescription: String? = null,
    val alertTryAgain: String? = null,
    // colors
    val overlayBackgroundColor: String? = null,
    val progressRingColor: String? = null,
    val progressRingTrackColor: String? = null,
    val directionArrowColor: String? = null,
    val appFontColor: String? = null,
    val alertTitleFontColor: String? = null,
    val alertDescriptionFontColor: String? = null,
    val alertTryAgainFontColor: String? = null,
    val alertBackgroundColor: String? = null,
    // behaviour
    val ovalViewAnimationDuration: Int? = null,
    // preparation screen (shown only when preparationMessage AND preparationAnimation are set)
    val preparationMessage: String? = null,
    val preparationButtonText: String? = null,
    val preparationButtonTextColor: String? = null,
    val preparationButtonBackgroundColor: String? = null,
    val preparationButtonRadius: Float? = null,
    val preparationOverlayColor: String? = null,
    val preparationAnimation: String? = null,
    val preparationAnimationBackgroundColor: String? = null,
    val preparationAnimationOpacity: Float? = null,
    // processing (capture) screen
    val processingAnimation: String? = null,
    val faceGuideDrawable: String? = null,
    val processingAnimationOpacity: Float? = null,
) : JSONConvertable
