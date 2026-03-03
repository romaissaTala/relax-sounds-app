import '../entities/sound.dart';

// Interface — domain layer doesn't know about Firebase or Freesound
abstract class SoundsRepository {
  Future<List<Sound>> getSounds();
  Future<List<Sound>> getSoundsByCategory(String category);
  Future<List<Sound>> getFeaturedSounds();
  Future<List<Sound>> searchSounds(String query);
}