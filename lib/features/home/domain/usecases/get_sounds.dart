import '../entities/sound.dart';
import '../repositories/sounds_repository.dart';

class GetSoundsUseCase {
  final SoundsRepository _repo;
  GetSoundsUseCase(this._repo);

  Future<List<Sound>> execute() => _repo.getSounds();
}