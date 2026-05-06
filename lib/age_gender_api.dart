import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class FaceBox {
  final int x;
  final int y;
  final int width;
  final int height;

  FaceBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory FaceBox.fromJson(Map<String, dynamic> json) {
    return FaceBox(
      x: json['x'] as int,
      y: json['y'] as int,
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }
}

class AgeGenderResult {
  final bool success;
  final bool faceDetected;
  final String? message;
  final FaceBox? faceBox;
  final double? age;
  final String? gender;
  final double? femaleProbability;
  final double? maleProbability;

  AgeGenderResult({
    required this.success,
    required this.faceDetected,
    this.message,
    this.faceBox,
    this.age,
    this.gender,
    this.femaleProbability,
    this.maleProbability,
  });

  factory AgeGenderResult.fromJson(Map<String, dynamic> json) {
    FaceBox? faceBox;
    if (json['face_box'] != null) {
      faceBox = FaceBox.fromJson(json['face_box'] as Map<String, dynamic>);
    }

    return AgeGenderResult(
      success: json['success'] as bool,
      faceDetected: json['face_detected'] as bool? ?? false,
      message: json['message'] as String?,
      faceBox: faceBox,
      age: (json['age'] as num?)?.toDouble(),
      gender: json['gender'] as String?,
      femaleProbability: (json['female_probability'] as num?)?.toDouble(),
      maleProbability: (json['male_probability'] as num?)?.toDouble(),
    );
  }
}

class AgeGenderApi {
  static const String predictUrl =
      'https://rahena-age-gender.hf.space/predict';

  static Future<AgeGenderResult> predict(File imageFile) async {
    final uri = Uri.parse(predictUrl);

    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
      ),
    );

    final streamedResponse = await request.send().timeout(
          const Duration(seconds: 120),
        );

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception(
        'API error ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return AgeGenderResult.fromJson(data);
  }
}
