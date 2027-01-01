import 'dart:typed_data';

import 'package:developerz/models/developer.dart';
import 'package:developerz/models/project.dart';
import 'package:developerz/services/api_client.dart';

typedef SearchResults = ({List<Developer> developers, List<Project> projects});

class DeveloperService {
  final ApiClient _api;

  const DeveloperService(this._api);

  Future<List<Developer>> recent() async => _toDevelopers(await _api.get('/developers'));

  Future<Developer> byId(String id) async => Developer.fromJson(await _api.get('/developers/$id'));

  Future<List<Developer>> followers(String id) async =>
      _toDevelopers(await _api.get('/developers/$id/followers'));

  Future<List<Developer>> following(String id) async =>
      _toDevelopers(await _api.get('/developers/$id/following'));

  Future<void> follow(String id) => _api.put('/developers/$id/follow');

  Future<void> unfollow(String id) => _api.delete('/developers/$id/follow');

  Future<Developer> me() async => Developer.fromJson(await _api.get('/me'));

  Future<Developer> updateMe(Map<String, Object> fields, {Uint8List? image}) async =>
      Developer.fromJson(await _api.sendForm('PATCH', '/me', fields, image: image));

  /// Names of common skills, offered as suggestions.
  Future<List<String>> skills() async => List<String>.from(await _api.get('/skills') as List);

  Future<SearchResults> search(String query) async {
    final json = await _api.get('/search', {'q': query});
    return (
      developers: _toDevelopers(json['developers']),
      projects: [for (final item in json['projects'] as List) Project.fromJson(item)],
    );
  }

  List<Developer> _toDevelopers(dynamic json) => [
    for (final item in json as List) Developer.fromJson(item),
  ];
}
