import 'dart:io';
import 'package:canbridge_seller_clean/main.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class TestUploadPage extends StatefulWidget {
  const TestUploadPage({super.key});

  @override
  State<TestUploadPage> createState() => _TestUploadPageState();
}

class _TestUploadPageState extends State<TestUploadPage> {
  final Dio dio = Dio();
  bool loading = false;
  String result = "";

  Future<File> _urlToFile(String url, String filename) async {
    final response = await http.get(Uri.parse(url));
    final documentDirectory = await getTemporaryDirectory();
    final file = File("${documentDirectory.path}/$filename");
    file.writeAsBytesSync(response.bodyBytes);
    return file;
  }

  Future<void> sendData() async {
    setState(() {
      loading = true;
      result = "";
    });

    try {
      // Static test images (using picsum as placeholders)
      File carRegistration = await _urlToFile(
        "https://picsum.photos/200/300",
        "car_registration.png",
      );

      File carPic1 = await _urlToFile(
        "https://picsum.photos/200/301",
        "car_pic1.png",
      );

      File carPic2 = await _urlToFile(
        "https://picsum.photos/200/302",
        "car_pic2.png",
      );
      File carRegistration2 = await _urlToFile(
        "https://picsum.photos/200/303",
        "car_registration.png",
      );

      File carPic12 = await _urlToFile(
        "https://picsum.photos/200/304",
        "car_pic1.png",
      );

      File carPic22 = await _urlToFile(
        "https://picsum.photos/200/305",
        "car_pic2.png",
      );
      final formData = FormData.fromMap({
        "_method": "PUT",

        // Service 0
        "services[0][category_id]": "5",
        "services[0][price]": "100",
        "services[0][passengers_count]": "4",
        "services[0][price_per_km]": "10",
        "services[0][car_registration]": await MultipartFile.fromFile(
          carRegistration.path,
          filename: "car_registration.png",
        ),
        "services[0][car_pictures][0]": await MultipartFile.fromFile(
          carPic1.path,
          filename: "car_pic1.png",
        ),
        "services[0][car_pictures][1]": await MultipartFile.fromFile(
          carPic2.path,
          filename: "car_pic2.png",
        ),

        // Service 1 (duplicate category for testing replacement)
        "services[1][category_id]": "1",
        "services[1][price]": "100",
        "services[1][passengers_count]": "4",
        "services[1][price_per_km]": "10",
        "services[1][car_registration]": await MultipartFile.fromFile(
          carRegistration2.path,
          filename: "car_registration.png",
        ),
        "services[1][car_pictures][0]": await MultipartFile.fromFile(
          carPic12.path,
          filename: "car_pic1.png",
        ),
        "services[1][car_pictures][1]": await MultipartFile.fromFile(
          carPic22.path,
          filename: "car_pic2.png",
        ),
      });

      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/provider/packages/14/add-service",
        data: formData,
        options: Options(
          headers: {
            "Authorization": "Bearer ${constants.token}", // your token
            "Accept": "application/json",
          },
        ),
      );
      print(response.data);
      setState(() {
        loading = false;
        result = "✅ Success: ${response.data}";
      });
    } catch (e) {
      setState(() {
        loading = false;
        result = "❌ Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Test API Upload")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: sendData, child: const Text("Send Data")),
            const SizedBox(height: 20),
            Text(result),
          ],
        ),
      ),
    );
  }
}
