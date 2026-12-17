package ai.amani.flutter_amanisdk.modules

import ai.amani.flutter_amanisdk.R
import ai.amani.flutter_amanisdk.modules.config_models.PoseEstimationSettings
import ai.amani.flutter_amanisdk.modules.config_models.PoseEstimationV2Settings
import ai.amani.sdk.interfaces.ExceptionCallBack
import ai.amani.sdk.Amani
import ai.amani.sdk.modules.selfie.pose_estimation.observable.OnFailurePoseEstimation
import ai.amani.sdk.modules.selfie.pose_estimation.observable.PoseEstimationObserver
import android.app.Activity
import android.graphics.Bitmap
import android.graphics.Color
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.FrameLayout
import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.lang.Exception

class PoseEstimation: Module {
    private val poseEstimationModule = Amani.sharedInstance().SelfiePoseEstimation()
    private var docType: String = "XXX_SE_0"
    private var frag: Fragment? = null
    var closeButton: Button? = null
    private var settings: PoseEstimationSettings? = null
    private var videoRecordEnabled = false

    companion object {
        val instance = PoseEstimation()
    }

    override fun start(stepID: Int, activity: Activity, result: MethodChannel.Result) {

        if (settings == null) {
            result.error("30003", "Settings not set", null)
            return
        }

        if (frag != null) {
            result.error(
                "30021",
                "Start function is already triggered before",
                "You cannot call start function before previous session is end up."
            )
            return
        }

        val observer: PoseEstimationObserver = object : PoseEstimationObserver {
            override fun onError(error: Error) {
                frag?.let {
                    (activity as FragmentActivity).supportFragmentManager.
                    beginTransaction().remove(it).commit()
                }

                activity.runOnUiThread {
                    closeButton?.visibility = View.GONE
                }

                result.error("30006", error.message, null)
            }

            override fun onFailure(reason: OnFailurePoseEstimation, currentAttempt: Int) {

            }

            override fun onSuccess(bitmap: Bitmap?) {
                if (bitmap != null) {
                   val stream = ByteArrayOutputStream()
                    bitmap.compress(Bitmap.CompressFormat.JPEG, 100, stream)
                    result.success(stream.toByteArray())

                    activity.runOnUiThread {
                        closeButton?.visibility = View.GONE
                    }

                    (activity as FragmentActivity).removeFragment(frag)

                    frag = null
                }
            }
        }

        frag = poseEstimationModule
                .Builder()
       .userInterfaceTexts(
           settings!!.faceIsTooFar,
           settings!!.faceNotStraight,
           settings!!.faceNotInside,
           settings!!.holdPhoneVertically,
           settings!!.alertTitle,
           settings!!.alertDescription,
           settings!!.alertTryAgain,
           settings!!.turnLeft,
           settings!!.turnRight,
           settings!!.turnUp,
           settings!!.turnDown,
           settings!!.lookStraight
        ).userInterfaceColors(
                ovalViewStartColor = R.color.pose_estimation_oval_view_start,
                ovalViewSuccessColor = R.color.pose_estimation_oval_view_success,
                ovalViewErrorColor =  R.color.pose_estimation_oval_view_error,
                alertTitleFontColor = R.color.pose_estimation_alert_title,
                alertDescriptionFontColor = R.color.pose_estimation_alert_description,
                alertTryAgainFontColor = R.color.pose_estimation_alert_try_again,
                alertBackgroundFontColor = R.color.pose_estimation_alert_background,
                appFontColor =  R.color.pose_estimation_font
        ).userInterfaceVisibilities(
                settings!!.mainGuideVisibility,
                settings!!.secondaryGuideVisibility
        ).userInterfaceDrawables(
                        R.drawable.pose_esitmation_main_guide_left,
                        R.drawable.pose_estimation_main_guide_right,
                        R.drawable.pose_estimation_main_guide_up,
                        R.drawable.pose_estimation_main_guide_down,
                        R.drawable.pose_estimation_main_guide_straight,
                        R.drawable.pose_estimation_secondary_guide_left,
                        R.drawable.pose_estimation_secondary_guide_right,
                        R.drawable.pose_estimation_secondary_guide_up,
                        R.drawable.pose_estimation_secondary_guide_down,
        )
        .ovalViewAnimationDurationMilSec(settings!!.animationDuration)
        .requestedPoseNumber(settings!!.poseCount)
        .videoRecord(this.videoRecordEnabled)
        .observe(observer).build(activity)

        (activity as FragmentActivity)
        val id = 0x123456
        val context = activity.applicationContext
        val viewParams = FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
        val container = FrameLayout(context)
        container.id = id
        activity.addContentView(container, viewParams)

        closeButton = container.setupBackButton(R.drawable.baseline_close_24, onClick = {
            activity.removeFragment(frag)
            frag = null
        })

        activity.replaceFragment(
            containerViewId = id,
            fragment = frag
        )
    }

    /**
     * Starts the 360° head-rotation (v2) flow. Mirrors [start]: the fragment is hosted in a
     * full-screen container with a close button, and the captured selfie is returned as JPEG bytes.
     */
    @OptIn(ai.amani.base.annotiations.AmaniExperimental::class)
    fun startV2(v2: PoseEstimationV2Settings, activity: Activity, result: MethodChannel.Result) {
        if (frag != null) {
            result.error(
                "30021",
                "Start function is already triggered before",
                "You cannot call start function before previous session is end up."
            )
            return
        }
        val fragmentActivity = activity as FragmentActivity

        // MethodChannel.Result throws when answered twice; onSuccess / onError / onException can overlap.
        var replied = false
        val reply: (() -> Unit) -> Unit = { action ->
            if (!replied) {
                replied = true
                action()
            }
        }
        val dismiss: () -> Unit = {
            frag?.let { fragmentActivity.removeFragment(it) }
            frag = null
            activity.runOnUiThread { closeButton?.visibility = View.GONE }
        }

        val raw = { name: String? -> resId(activity, name, "raw") }
        val drawable = { name: String? -> resId(activity, name, "drawable") }

        val builder = poseEstimationModule.BuilderV2()
            .documentType(docType)
            .videoRecord(videoRecordEnabled)
            .userInterfaceTexts(
                faceStraight = v2.faceStraight,
                turnLeft = v2.turnLeft,
                turnRight = v2.turnRight,
                faceNotInside = v2.faceNotInside,
                faceTooFar = v2.faceTooFar,
                holdPhoneVertically = v2.holdPhoneVertically,
                keepRotating = v2.keepRotating,
                alertTitle = v2.alertTitle,
                alertDescription = v2.alertDescription,
                alertTryAgain = v2.alertTryAgain,
            )
            .userInterfaceColors(
                overlayBackgroundColor = parseColor(v2.overlayBackgroundColor),
                progressRingColor = parseColor(v2.progressRingColor),
                progressRingTrackColor = parseColor(v2.progressRingTrackColor),
                directionArrowColor = parseColor(v2.directionArrowColor),
                appFontColor = parseColor(v2.appFontColor),
                alertTitleFontColor = parseColor(v2.alertTitleFontColor),
                alertDescriptionFontColor = parseColor(v2.alertDescriptionFontColor),
                alertTryAgainFontColor = parseColor(v2.alertTryAgainFontColor),
                alertBackgroundColor = parseColor(v2.alertBackgroundColor),
            )

        v2.ovalViewAnimationDuration?.let { builder.ovalViewAnimationDurationMilSec(it) }

        // The SDK ignores the preparation screen unless an animation is also supplied.
        val prepAnimation = raw(v2.preparationAnimation)
        if (v2.preparationMessage != null && prepAnimation != 0) {
            try {
                builder.showPreparationScreenWithHexColors(
                    message = v2.preparationMessage,
                    buttonText = v2.preparationButtonText ?: "Start",
                    buttonTextColor = v2.preparationButtonTextColor,
                    buttonBackgroundColor = v2.preparationButtonBackgroundColor,
                    buttonRadiusDp = v2.preparationButtonRadius ?: 28f,
                    overlayColor = v2.preparationOverlayColor,
                )
                builder.preparationAnimation(
                    animation = prepAnimation,
                    backgroundColor = v2.preparationAnimationBackgroundColor ?: "#000000",
                    opacity = (v2.preparationAnimationOpacity ?: 1f).coerceIn(0f, 1f),
                )
            } catch (e: IllegalArgumentException) {
                result.error("30003", "Invalid preparation screen color: ${e.message}", null)
                return
            }
        }

        val processingAnimation = raw(v2.processingAnimation)
        val faceGuide = drawable(v2.faceGuideDrawable)
        if (processingAnimation != 0 || faceGuide != 0) {
            builder.processingAnimation(
                animation = processingAnimation,
                faceGuideDrawable = faceGuide,
                opacity = (v2.processingAnimationOpacity ?: 1f).coerceIn(0f, 1f),
            )
        }

        builder.onException(object : ExceptionCallBack {
            override fun onException(exception: Exception) {
                reply { result.error("30034", exception.message, null) }
                dismiss()
            }
        })

        builder.observe(object : PoseEstimationObserver {
            override fun onError(error: Error) {
                reply { result.error("30006", error.message, null) }
                dismiss()
            }

            override fun onFailure(reason: OnFailurePoseEstimation, currentAttempt: Int) {
                // The SDK shows its own retry alert; the flow ends through onError after the last attempt.
            }

            override fun onSuccess(bitmap: Bitmap?) {
                if (bitmap == null) return
                val stream = ByteArrayOutputStream()
                bitmap.compress(Bitmap.CompressFormat.JPEG, 100, stream)
                reply { result.success(stream.toByteArray()) }
                dismiss()
            }
        })

        frag = builder.build(activity)
        if (frag == null) {
            reply { result.error("30035", "PoseEstimation v2 could not be built", null) }
            return
        }

        val id = 0x123456
        val container = FrameLayout(activity.applicationContext)
        container.id = id
        activity.addContentView(
            container,
            FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
        )
        closeButton = container.setupBackButton(R.drawable.baseline_close_24, onClick = {
            activity.removeFragment(frag)
            frag = null
        })
        activity.replaceFragment(containerViewId = id, fragment = frag)
    }

    private fun resId(activity: Activity, name: String?, type: String): Int {
        if (name.isNullOrBlank()) return 0
        return activity.resources.getIdentifier(name, type, activity.packageName)
    }

    /** Accepts `#RRGGBB`, `#AARRGGBB`, a color name, or a bare `RRGGBB` hex string. */
    private fun parseColor(hex: String?): Int? {
        if (hex.isNullOrBlank()) return null
        for (candidate in listOf(hex, "#$hex")) {
            try {
                return Color.parseColor(candidate)
            } catch (_: IllegalArgumentException) {
                // try the next form
            }
        }
        return null
    }

    fun backPressHandle(activity: Activity, result: MethodChannel.Result) {
        if (frag == null){
            result.error("30001",
                    "You must call this function while the" +
                            "module is running", "You can ignore this message and return true" +
                    "from onWillPop()")
        } else {
            activity.runOnUiThread {
                frag?.let {
                    closeButton?.visibility = View.GONE
                    it.parentFragmentManager.beginTransaction().remove(it).commit()
                    frag = null
                    // This blocks the flutters back press action.
                    result.success(false)
                }
            }
        }
    }

    override fun upload(activity: Activity, result: MethodChannel.Result) {
        try {
            poseEstimationModule.upload((activity as FragmentActivity), docType) {
                result.success(it)
            }} catch (e: Exception) {
            result.error("30012", "Upload exception", e.message)
        }
    }

    /** Uploads the pose estimation selfie and returns {"isSuccess": Boolean, "documentId": String?}. */
    fun upload(activity: Activity, result: MethodChannel.Result, returnDocumentId: Boolean) {
        if (!returnDocumentId) { upload(activity, result); return }
        try {
            poseEstimationModule.upload(activity as FragmentActivity, docType, result.uploadResultCallBack("PoseEstimation"))
        } catch (e: Exception) {
            result.uploadResultFailure("PoseEstimation", e.message)
        }
    }

    override fun setType(type: String?, result: MethodChannel.Result) {
        if (type != null) {
            this.docType = type
            result.success(null)
        }
    }

    fun setSettings(poseEstimationSettings: PoseEstimationSettings) {
        this.settings = poseEstimationSettings
    }

    fun setVideoRecording(enabled: Boolean, result: MethodChannel.Result) {
        videoRecordEnabled = enabled
        result.success(null)
    }
}