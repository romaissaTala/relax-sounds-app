import '../entities/sound.dart';
import '../repositories/sounds_repository.dart';

class GetFeaturedSoundsUseCase {
  final SoundsRepository _repo;
  GetFeaturedSoundsUseCase(this._repo);

  Future<List<Sound>> execute() => _repo.getFeaturedSounds();
}