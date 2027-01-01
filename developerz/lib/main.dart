import 'package:developerz/app.dart';
import 'package:developerz/config.dart';
import 'package:developerz/services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(DeveloperzApp(api: ApiClient(http.Client(), baseUrl: apiUrl)));
}
