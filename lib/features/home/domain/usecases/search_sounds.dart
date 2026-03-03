import '../entities/sound.dart';
import '../repositories/sounds_repository.dart';

class SearchSoundsUseCase {
  final SoundsRepository _repo;
  SearchSoundsUseCase(this._repo);

  Future<List<Sound>> execute(String query) => _repo.searchSounds(query);
}