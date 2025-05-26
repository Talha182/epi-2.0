class Province {
  final int id;
  final String name;
  final List<District> districts;

  Province({required this.id, required this.name, required this.districts});

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      id: json['id'],
      name: json['name'],
      districts:
      (json['districts'] as List).map((d) => District.fromJson(d)).toList(),
    );
  }
}

class District {
  final int id;
  final String name;
  final List<Tehsil> tehsils;

  District({required this.id, required this.name, required this.tehsils});

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      id: json['id'],
      name: json['name'],
      tehsils:
      (json['tehsils'] as List).map((t) => Tehsil.fromJson(t)).toList(),
    );
  }
}

class Tehsil {
  final int id;
  final String name;
  final List<UnionCouncil> unionCouncils;

  Tehsil({required this.id, required this.name, required this.unionCouncils});

  factory Tehsil.fromJson(Map<String, dynamic> json) {
    return Tehsil(
      id: json['id'],
      name: json['name'],
      unionCouncils: (json['union_councils'] as List)
          .map((uc) => UnionCouncil.fromJson(uc))
          .toList(),
    );
  }
}

class UnionCouncil {
  final int id;
  final String name;

  UnionCouncil({required this.id, required this.name});

  factory UnionCouncil.fromJson(Map<String, dynamic> json) {
    return UnionCouncil(
      id: json['id'],
      name: json['name'],
    );
  }
}
