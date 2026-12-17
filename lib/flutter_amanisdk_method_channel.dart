import 'package:meta/meta.dart';
import 'package:flutter_amanisdk/common/models/upload_result.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_amanisdk/common/models/android/auto_selfie_settings.dart';
import 'package:flutter_amanisdk/common/models/android/pose_estimation_settings.dart';
import 'package:flutter_amanisdk/common/models/android/pose_estimation_v2_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/auto_selfie_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/pose_estimation_settings.dart';
import 'package:flutter_amanisdk/common/models/ios/pose_estimation_v2_settings.dart';

import 'amanisdk_platform_interface.dart';
import 'common/models/nvi_data.dart';

/// An implementation of [AmaniSDKPlatform] that uses method channels.
class MethodChannelAmaniSDK extends AmaniSDKPlatform {
  /// The method channel used to interact with the native platform.
  @override
  // ignore: overridden_fields
  final methodChannel = const MethodChannel('amanisdk_method_channel');

    @override
  Future<void> setConfigure({
    required String server,
    required List<String> enabledFeatures,
    String? sharedSecret,
    String uploadSource = "KYC"
  }) async {
    await methodChannel.invokeMethod('setConfigure', <String, dynamic>{
      'server': server,
      'enabledFeatures': enabledFeatures,
      'sharedSecret': sharedSecret,
      'uploadSource': uploadSource,
    });
  }

  @override
  Future<void> setUploadSource(String uploadSource) async {
    await methodChannel.invokeMethod('setUploadSource', <String, dynamic>{
      'uploadSource': uploadSource,
    });
  }

  @override
  Future<void> setUploadSourceString(String uploadSource) async {
    await methodChannel.invokeMethod('setUploadSourceString', <String, dynamic>{
      'uploadSource': uploadSource,
    });
  }

  @override
  Future<bool?> startAmaniSDKWithConfigure(
    String token,
    String id,
    String? birthDate,
    String? expireDate,
    String? documentNo,
    bool geoLocation,
    String? language,
    String? email,
    String? phone,
    String? name,
  ) async {
    final result = await methodChannel.invokeMethod(
      'startAmaniSDKWithConfigure',
      <String, dynamic>{
        'token': token,
        'id': id,
        'birthDate': birthDate,
        'expireDate': expireDate,
        'documentNo': documentNo,
        'geoLocation': geoLocation,
        'lang': language,
        'email': email,
        'phone': phone,
        'name': name,
      },
    );
    return result;
  }

  @override
  Future<dynamic> startIDCapture(int stepID) async {
    try {
      final dynamic imageData = await methodChannel
          .invokeMethod<dynamic>('startIDCapture', {"stepID": stepID});
      return imageData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> uploadIDCapture() async {
    try {
      final bool isDone = await methodChannel.invokeMethod('uploadIDCapture');
      return isDone;
    } catch (err) {
      rethrow;
    }
  }

  // Not part of AmaniSDKPlatform; kept for direct MethodChannelAmaniSDK callers.
  Future<String?> getMrzRequest() async {
    // The result is MRZ-derived personal data: it is returned to the caller but
    // never printed, because debug output reaches device logs.
    final String? result = await methodChannel.invokeMethod<String>('getMrz');
    if (result == null) return null;
    try {
      return json.decode(json.encode(result)) as String?;
    } on FormatException catch (_) {
      debugPrint("[AmaniSDK] getMrz result could not be decoded");
      return null;
    }
  }

  @override
  Future<void> setIDCaptureType(String type) async {
    try {
      await methodChannel.invokeMethod('setIDCaptureType', {"type": type});
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> setIDCaptureVideoRecording(bool enabled) async {
    await methodChannel.invokeMethod(
        "setIDCaptureVideoRecordingEnabled", {"enabled": enabled});
  }

  @override
  Future<void> setIDCaptureHologramDetection(bool enabled) async {
    await methodChannel
        .invokeMethod("setIDCaptureHologramDetection", {"enabled": enabled});
  }

  @override
  Future<void> setIDCaptureManualButtonTimeout(int timeout) async {
    try {
      await methodChannel.invokeMethod(
          'setIDCaptureManualButtonTimeout', {"timeout": timeout});
    } catch (err) {
      rethrow;
    }
  }
  

  @override
  Future<bool> iOSStartIDCaptureNFC(Map<String, dynamic> mrzResult) async {
    String mrzDocumentNo = "";
    String mrzDateOfBirth = "";
    String mrzDateOfExpire = "";
    try {
       if (mrzResult.isNotEmpty) {
        mrzResult.forEach((key, value) {
          // Values come from a native event; tolerate null/non-string entries.
          final text = value?.toString() ?? "";
          if (key == "mrzDocumentNumber") {
            mrzDocumentNo = text;
          } else if (key == "mrzExpiryDate") {
            mrzDateOfExpire = text;
          } else if (key == "mrzBirthDate") {
            mrzDateOfBirth = text;
          }
        });
        
      }
      final bool isDone = await methodChannel.invokeMethod('iosIDCaptureNFC', {
        "birthDate": mrzDateOfBirth,
        "expireDate": mrzDateOfExpire,
        "documentNo": mrzDocumentNo
    });
      return isDone;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> androidSetUsesNFC(bool usesNFC) async {
    await methodChannel.invokeMethod("setIDCaptureNFC", {"usesNFC": usesNFC});
  }

  @override
  Future<bool> androidIDCaptureBackPressHandle() async {
    if (Platform.isAndroid) {
      try {
        final bool result =
            await methodChannel.invokeMethod("idCaptureAndroidBackPressHandle");
        return result;
      } catch (e) {
        rethrow;
      }
    } else {
      return true;
    }
  }

  @override
  Future<bool> initAmani(
      {required String server,
      required String customerToken,
      required String customerIdCardNumber,
      required bool useLocation,
      required String lang,
      required String apiVersion,
      String? sharedSecret,
      String uploadSource = "KYC"}) async {
    try {
      final bool loginResult = await methodChannel.invokeMethod('initAmani', {
        "server": server,
        "customerToken": customerToken,
        "customerIdCardNumber": customerIdCardNumber,
        "useLocation": useLocation,
        "lang": lang,
        "sharedSecret": sharedSecret,
        "apiVersion": apiVersion,
        "uploadSource": uploadSource,
      });
      return loginResult;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<dynamic> startSelfie() async {
    try {
      final dynamic imgData =
          await methodChannel.invokeMethod<dynamic>('startSelfie');
      return imgData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> setSelfieType(String type) async {
    try {
      await methodChannel.invokeMethod('setSelfieType', {'type': type});
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidSelfieBackPressHandle() async {
    if (Platform.isAndroid) {
      try {
        final bool result =
            await methodChannel.invokeMethod("selfieAndroidBackPressHandle");
        return result;
      } catch (e) {
        rethrow;
      }
    } else {
      return true;
    }
  }

  @override
  Future<bool> uploadSelfie() async {
    try {
      final bool status = await methodChannel.invokeMethod('uploadSelfie');
      return status;
    } catch (err) {
      rethrow;
    }
  }

  // AutoSelfie
  @override
  Future<dynamic> startAutoSelfie(
      {required AndroidAutoSelfieSettings androidSettings,
      required IOSAutoSelfieSettings iosSettings}) async {
    final String androidSettingsJSON = jsonEncode(androidSettings);
    final String iosSettingsJSON = jsonEncode(iosSettings);
    try {
      final imgData = await methodChannel.invokeMethod('startAutoSelfie', {
        "iosSettings": iosSettingsJSON,
        "androidSettings": androidSettingsJSON
      });
      return imgData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> setAutoSelfieType({required String type}) async {
    try {
      await methodChannel.invokeMethod('setAutoSelfieType', {"type": type});
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidAutoSelfieBackPressHandle() async {
    if (Platform.isAndroid) {
      try {
        final bool result = await methodChannel
            .invokeMethod("bioLoginAndroidBackPressHandle");
        return result;
      } catch (e) {
        rethrow;
      }
    } else {
      return true;
    }
  }

  @override
  Future<bool> uploadAutoSelfie() async {
    try {
      final bool status = await methodChannel.invokeMethod('uploadAutoSelfie');
      return status;
    } catch (err) {
      rethrow;
    }
  }

  // Pose Estimation
  @override
  Future startPoseEstimation(
      {required AndroidPoseEstimationSettings androidPoseEstimationSettings,
      required IOSPoseEstimationSettings iosPoseEstimationSettings,
      PoseEstimationVersion iosVersion = PoseEstimationVersion.v1,
      IOSPoseEstimationV2Settings? iosPoseEstimationV2Settings,
      PoseEstimationVersion androidVersion = PoseEstimationVersion.v1,
      AndroidPoseEstimationV2Settings? androidPoseEstimationV2Settings}) async {
    final String androidSettingsJSON =
        jsonEncode(androidPoseEstimationSettings);
    final String iosSettingsJSON = jsonEncode(iosPoseEstimationSettings);
    final String iosV2SettingsJSON =
        jsonEncode((iosPoseEstimationV2Settings ?? IOSPoseEstimationV2Settings()).toJson());
    final String androidV2SettingsJSON = jsonEncode(
        (androidPoseEstimationV2Settings ?? AndroidPoseEstimationV2Settings())
            .toJson());
    try {
      final dynamic imgData =
          await methodChannel.invokeMethod('startPoseEstimation', {
        "androidSettings": androidSettingsJSON,
        "iosSettings": iosSettingsJSON,
        "iosVersion": iosVersion.name,
        "iosV2Settings": iosV2SettingsJSON,
        "androidVersion": androidVersion.name,
        "androidV2Settings": androidV2SettingsJSON,
      });
      return imgData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidPoseEstimationBackPressHandle() async {
    if (Platform.isAndroid) {
      try {
        final bool result = await methodChannel
            .invokeMethod("poseEstimationAndroidBackPressHandle");
        return result;
      } catch (e) {
        rethrow;
      }
    } else {
      return true;
    }
  }

  @override
  Future<bool> uploadPoseEstimation() async {
    try {
      final bool isDone =
          await methodChannel.invokeMethod('uploadPoseEstimation');
      return isDone;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> setPoseEstimationType(String type) async {
    try {
      await methodChannel.invokeMethod('setPoseEstimationType', {"type": type});
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> setPoseEstimationVideoRecording(bool enabled) async {
    await methodChannel
        .invokeMethod("setPoseEstimationVideoRecording", {"enabled": enabled});
  }

 // Speech Verifier
  @override
  Future<dynamic> startSpeechVerifier({
    String? iosSettings,
    String? androidSettings,
  }) async {
    try {
      final dynamic imgData = await methodChannel.invokeMethod(
        'startSpeechVerifier',
        {
          "iosSettings": iosSettings,
          "androidSettings": androidSettings,
        },
      );
      return imgData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> uploadSpeechVerifier() async {
    try {
      final bool isDone =
          await methodChannel.invokeMethod('uploadSpeechVerifier');
      return isDone;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidSpeechVerifierBackPressHandle() async {
    if (Platform.isAndroid) {
      try {
        final bool result = await methodChannel
            .invokeMethod("speechVerifierAndroidBackPressHandle");
        return result;
      } catch (e) {
        rethrow;
      }
    } else {
      return true;
    }
  }
  // NFC Capture For IOS
  @override
  Future<bool> iosNFCCaptureWithMRZCapture() async {
    try {
      final bool isSuccess =
          await methodChannel.invokeMethod('iOSstartNFCWithMRZCapture');
      return isSuccess;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> iOSNFCCaptureWithImageData(Uint8List imageData) async {
    try {
      final bool isSuccess = await methodChannel
          .invokeMethod('iOSstartNFCWithImageData', {'imageData': imageData});
      return isSuccess;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> iOSNFCCaptureWithNviData(NviModel nviModel) async {
    try {
      final bool isSuccess = await methodChannel.invokeMethod(
          'iOSstartNFCWithNviModel', {'nviData': nviModel.toMap()});
      return isSuccess;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> iosUploadNFCCapture() async {
    try {
      final bool isSuccess = await methodChannel.invokeMethod('iOSuploadNFC');
      return isSuccess;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> iosSetNFCType(String type) async {
    try {
      await methodChannel.invokeMethod('iOSsetNFCType', {"type": type});
    } catch (err) {
      rethrow;
    }
  }

  // NFC Capture For Android
  @override
  Future<bool> androidStartNFCListener(
      {String? birthDate, String? expireDate, String? documentNo}) async {
    try {
      var startRes = await methodChannel.invokeMethod('androidStartNFC', {
        "birthDate": birthDate,
        "expireDate": expireDate,
        "documentNo": documentNo
      });
      return startRes;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> androidDisableNFCListener() async {
    try {
      await methodChannel.invokeMethod('androidDisableNFC');
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> androidSetNFCType(String type) async {
    try {
      await methodChannel.invokeMethod('androidSetNFCType', {"type": type});
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidUploadNFC() async {
    try {
      final bool isDone = await methodChannel.invokeMethod('androidUploadNFC');
      return isDone;
    } catch (err) {
      rethrow;
    }
  }

  // BioLogin
  @override
  Future<void> initBioLogin(
      {required String server,
      required String token,
      required String customerId,
      required String attemptId,
      int? source,
      int? comparisonAdapter,
      String? sharedSecret}) async {
    try {
      await methodChannel.invokeMethod("initBioLogin", {
        "server": server,
        "token": token,
        "customerId": customerId,
        "attemptId": attemptId,
        "source": source,
        "comparisonAdapter": comparisonAdapter,
        "sharedSecret": sharedSecret,
      });
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<Uint8List?> startBioLoginWithAutoSelfie(
      {required IOSAutoSelfieSettings iosSettings,
      required AndroidAutoSelfieSettings androidSettings}) async {
    try {
      final imageData = await methodChannel
          .invokeMethod<Uint8List>("startBioLoginWithAutoSelfie", {
        "iosSettings": jsonEncode(iosSettings),
        "androidSettings": jsonEncode(androidSettings)
      });
      return imageData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<Uint8List?> iOSStartBioLoginWithPoseEstimation(
      {required IOSPoseEstimationSettings settings}) async {
    try {
      final imageData = await methodChannel
          .invokeMethod<Uint8List>("iOSStartBioLoginWithPoseEstimation", {
        "iosSettings": jsonEncode(settings),
      });
      return imageData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<Uint8List?> androidStartBioLoginWithPoseEstimation(
      {required AndroidPoseEstimationSettings settings}) async {
    try {
      final imageData = await methodChannel.invokeMethod<Uint8List>(
          "androidStartBioLoginWithPoseEstimation",
          {"androidSettings": jsonEncode(settings)});
      return imageData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<Uint8List?> startBioLoginWithManualSelfie(
      {required String androidSelfieDescriptionText}) async {
    try {
      final imageData = methodChannel.invokeMethod<Uint8List>(
          "startBioLoginWithManualSelfie",
          {"androidSelfieDescriptionText": androidSelfieDescriptionText});
      return imageData;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidBioLoginBackPressHandle() async {
    if (Platform.isAndroid) {
      try {
        final bool result = await methodChannel
            .invokeMethod("bioLoginAndroidBackPressHandle");
        return result;
      } catch (e) {
        rethrow;
      }
    } else {
      return true;
    }
  }

  @override
  Future<bool> uploadBioLogin() async {
    try {
      final bool isSuccess = await methodChannel.invokeMethod("uploadBioLogin");
      return isSuccess;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> getCustomerInfo() async {
    try {
      final Map<String, dynamic>? customerInfo = await methodChannel
          .invokeMapMethod<String, dynamic>("getCustomerInfo");
      return customerInfo;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<Uint8List?> startDocumentCaptureWithView(int documentCount) async {
    try {
      final Uint8List? resultingDocumentImage = await methodChannel
          .invokeMethod<Uint8List>(
              'startDocumentCapture', {'documentCount': documentCount});
      return resultingDocumentImage;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<void> documentCaptureSetType(String type) async {
    try {
      await methodChannel
          .invokeMethod('setDocumentCaptureType', {'type': type});
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> androidDocumentCaptureBackPressHandle() async {
    try {
      final backResult = await methodChannel
          .invokeMethod('androidDocumentCaptureBackPressHandle');
      return backResult;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> documentCaptureUpload(List<Map<String, dynamic>>? files) async {
    try {
      final bool uploadRes = await methodChannel
          .invokeMethod('documentCaptureUpload', {'files': files});
      return uploadRes;
    } catch (err) {
      rethrow;
    }
  }

  @override
  Future<bool> initAmaniWithEmail(
      {required String server,
      required String email,
      required String password,
      required String customerIdCardNumber,
      required bool useLocation,
      required String apiVersion,
      required String lang,
      String? sharedSecret,
      String uploadSource = "KYC"}) async {
    try {
      final bool loginResult =
          await methodChannel.invokeMethod('initAmaniWithEmail', {
        "server": server,
        "email": email,
        "password": password,
        "customerIdCardNumber": customerIdCardNumber,
        "useLocation": useLocation,
        "lang": lang,
        "sharedSecret": sharedSecret,
        "apiVersion": apiVersion,
        "uploadSource": uploadSource,
      });
      return loginResult;
    } catch (err) {
      rethrow;
    }
  }

  // MARK: Upload with documentId (internal)

  /// Passes a native upload payload to [onResult] and returns its `isSuccess`.
  // ignore: invalid_internal_annotation
  @internal
  bool deliverUploadResult(
      Map<String, dynamic> response, UploadResultCallback onResult) {
    final bool isSuccess = response['isSuccess'] == true;
    final dynamic documentId = response['documentId'];
    onResult(
      isSuccess,
      documentId is String && documentId.isNotEmpty ? documentId : null,
    );
    return isSuccess;
  }

  /// Calls a native upload method with `returnDocumentId: true`.
  /// The native side then returns {"isSuccess": Bool, "documentId": String?}
  /// instead of a Bool. Used by the SDK modules' `upload(onResult:)`.
  // ignore: invalid_internal_annotation
  @internal
  Future<Map<String, dynamic>> invokeUpload(String method,
      [Map<String, dynamic>? arguments]) async {
    final Map<dynamic, dynamic>? response =
        await methodChannel.invokeMethod<Map<dynamic, dynamic>>(
            method, {...?arguments, 'returnDocumentId': true});
    return Map<String, dynamic>.from(response ?? const {});
  }

  // MARK: Signature

  @override
  Future<bool> androidSignatureBackPressHandle() async {
    final bool? res =
        await methodChannel.invokeMethod<bool>('signatureAndroidBackPressHandle');
    return res ?? true;
  }

  @override
  Future<dynamic> startSignature(Map<String, dynamic> settings) async {
    return await methodChannel.invokeMethod<dynamic>('startSignature', settings);
  }

  @override
  Future<bool> uploadSignature() async {
    final bool? isDone = await methodChannel.invokeMethod<bool>('uploadSignature');
    return isDone ?? false;
  }
}
