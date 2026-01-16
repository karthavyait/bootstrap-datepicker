import 'package:viveka_anubhuti/data/local/local_data_source.dart';
import 'package:viveka_anubhuti/data/remote/remote_data_source.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';

class ExhibitRepository {
  ExhibitRepository({
    LocalDataSource? localDataSource,
    RemoteDataSource? remoteDataSource,
  })  : _localDataSource = localDataSource ?? LocalDataSource.instance,
        _remoteDataSource = remoteDataSource ?? const RemoteDataSource();

  final LocalDataSource _localDataSource;
  final RemoteDataSource _remoteDataSource;

  Future<List<Exhibit>> getExhibits() async {
    return _localDataSource.fetchExhibits();
  }

  Future<int> addExhibit(Exhibit exhibit) async {
    return _localDataSource.insertExhibit(exhibit);
  }

  Future<int> updateExhibit(Exhibit exhibit) async {
    return _localDataSource.updateExhibit(exhibit);
  }

  Future<int> deleteExhibit(int id) async {
    return _localDataSource.deleteExhibit(id);
  }

  Future<void> syncWithRemote() async {
    return _remoteDataSource.syncExhibits();
  }
}
