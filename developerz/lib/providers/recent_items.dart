import 'package:developerz/models/developer.dart';
import 'package:developerz/models/project.dart';
import 'package:developerz/services/api_client.dart';
import 'package:flutter/foundation.dart';

/// A list on the home tabs, kept here so other screens can refresh it.
abstract class RecentItems<T> extends ChangeNotifier {
  final Future<List<T>> Function() _fetch;

  List<T>? _items;
  String? _error;

  RecentItems(this._fetch);

  /// Null until the first load succeeds.
  List<T>? get items => _items;
  String? get error => _error;

  Future<void> load() async {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
    try {
      _items = await _fetch();
    } on ApiException catch (error) {
      _error = error.message;
    }
    notifyListeners();
  }
}

class RecentDevelopers extends RecentItems<Developer> {
  RecentDevelopers(super.fetch);
}

class RecentProjects extends RecentItems<Project> {
  RecentProjects(super.fetch);
}
