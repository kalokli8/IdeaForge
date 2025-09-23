import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gallery_saver_updated/gallery_saver.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../helper/global.dart';

enum Status { none, loading, complete }

class ImageController extends GetxController {
  final textC = TextEditingController();

  final status = Status.none.obs;

  final url = ''.obs;

  final imageList = <String>[].obs;

  Future<void> createAIImage() async {
    if (textC.text.trim().isNotEmpty) {
      // COMMENTED OUT API CALL FOR TESTING
      // OpenAI.apiKey = apiKey;
      status.value = Status.loading;

      // OpenAIImageModel image = await OpenAI.instance.image.create(
      //   prompt: textC.text,
      //   n: 1,
      //   size: OpenAIImageSize.size512,
      //   responseFormat: OpenAIImageResponseFormat.url,
      // );
      // url.value = image.data[0].url.toString();

      // TEST DATA RESPONSE
      await Future.delayed(const Duration(seconds: 3)); // Simulate API delay
      url.value =
          "https://picsum.photos/512/512?random=${DateTime.now().millisecondsSinceEpoch}";

      status.value = Status.complete;
    } else {
      // MyDialog.info('Provide some beautiful image description!'); // Commented out for BLoC migration
    }
  }

  void downloadImage() async {
    try {
      //To show loading
      // MyDialog.showLoadingDialog(); // Commented out for BLoC migration

      final bytes = (await get(Uri.parse(url.value))).bodyBytes;
      final dir = await getTemporaryDirectory();

      final file = await File('${dir.path}/ai_image.png').writeAsBytes(bytes);

      //save image to gallery
      await GallerySaver.saveImage(file.path, albumName: appName)
          .then((success) {
        //hide loading
        Get.back();

        // MyDialog.success('Image Downloaded to Gallery!'); // Commented out for BLoC migration
      });
    } catch (error) {
      //hide loading
      Get.back();
      // MyDialog.error('Something Went Wrong (Try again in sometime)!'); // Commented out for BLoC migration
    }
  }

  void shareImage() async {
    try {
      //To show loading
      // MyDialog.showLoadingDialog(); // Commented out for BLoC migration

      final bytes = (await get(Uri.parse(url.value))).bodyBytes;
      final dir = await getTemporaryDirectory();
      final file = await File('${dir.path}/ai_image.png').writeAsBytes(bytes);

      //hide loading
      Get.back();

      await Share.shareXFiles([XFile(file.path)],
          text:
              'Check out this Amazing Image created by IdeaForge App by Peter Li');
    } catch (error) {
      //hide loading
      Get.back();
      // MyDialog.error('Something Went Wrong (Try again in sometime)!'); // Commented out for BLoC migration
    }
  }

  Future<void> searchAiImage() async {
    //if prompt is not empty
    if (textC.text.trim().isNotEmpty) {
      status.value = Status.loading;

      // COMMENTED OUT API CALL FOR TESTING
      // imageList.value = await APIs.searchAiImages(textC.text);

      // TEST DATA RESPONSE
      await Future.delayed(const Duration(seconds: 2)); // Simulate API delay
      imageList.value = [
        "https://picsum.photos/512/512?random=1",
        "https://picsum.photos/512/512?random=2",
        "https://picsum.photos/512/512?random=3",
        "https://picsum.photos/512/512?random=4",
      ];

      if (imageList.isEmpty) {
        // MyDialog.error('Something went wrong (Try again in sometime)'); // Commented out for BLoC migration

        return;
      }

      url.value = imageList.first;

      status.value = Status.complete;
    } else {
      // MyDialog.info('Provide some beautiful image description!'); // Commented out for BLoC migration
    }
  }
}
