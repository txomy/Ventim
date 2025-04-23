enum Genre {
  techno,
  hiphop,
  pop,
  rock,
  jazz,
  classical,
  art,
  networking,
  gaming,
  sports,
  other,
}

extension GenreExtension on Genre {
  static Genre fromString(String str) {
    switch (str.toLowerCase()) {
      case 'techno':
        return Genre.techno;
      case 'hiphop':
        return Genre.hiphop;
      case 'pop':
        return Genre.pop;
      case 'rock':
        return Genre.rock;
      case 'jazz':
        return Genre.jazz;
      case 'classical':
        return Genre.classical;
      case 'art':
        return Genre.art;
      case 'networking':
        return Genre.networking;
      case 'gaming':
        return Genre.gaming;
      case 'sports':
        return Genre.sports;
      default:
        return Genre.other;
    }
  }

  String get name {
    return toString().split('.').last;
  }

  String get label {
    switch (this) {
      case Genre.techno:
        return 'Techno';
      case Genre.hiphop:
        return 'Hip-Hop';
      case Genre.pop:
        return 'Pop';
      case Genre.rock:
        return 'Rock';
      case Genre.jazz:
        return 'Jazz';
      case Genre.classical:
        return 'Klassik';
      case Genre.art:
        return 'Kunst';
      case Genre.networking:
        return 'Networking';
      case Genre.gaming:
        return 'Gaming';
      case Genre.sports:
        return 'Sport';
      case Genre.other:
        return 'Sonstiges';
    }
  }
}
