import 'artisan_model.dart';



/// Artisan with recommendation score for ranked lists.

class RankedArtisan {

  const RankedArtisan({

    required this.artisan,

    required this.score,

    this.distanceKm,

  });



  final ArtisanModel artisan;

  final double score;

  final double? distanceKm;

}

