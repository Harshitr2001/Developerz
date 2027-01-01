import 'dart:typed_data';

import 'package:developerz/models/project.dart';
import 'package:developerz/services/api_client.dart';

class ProjectService {
  final ApiClient _api;

  const ProjectService(this._api);

  Future<List<Project>> recent() async => _toProjects(await _api.get('/projects'));

  Future<List<Project>> byDeveloper(String id) async =>
      _toProjects(await _api.get('/developers/$id/projects'));

  Future<Project> byId(String id) async => Project.fromJson(await _api.get('/projects/$id'));

  /// Adds a project, or changes the one with [id].
  Future<void> save(Map<String, Object> fields, {String? id, Uint8List? image}) => id == null
      ? _api.sendForm('POST', '/projects', fields, image: image)
      : _api.sendForm('PATCH', '/projects/$id', fields, image: image);

  Future<void> delete(String id) => _api.delete('/projects/$id');

  Future<Project> vote(String id, Vote vote) async =>
      Project.fromJson(await _api.put('/projects/$id/vote', {'vote': vote.name}));

  List<Project> _toProjects(dynamic json) => [
    for (final item in json as List) Project.fromJson(item),
  ];
}
