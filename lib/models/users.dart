class UserModel {
  String nama;
  String email;
  String nomor;
  String alamat;
  String? fotoPath;

  UserModel({
    required this.nama,
    required this.email,
    required this.nomor,
    required this.alamat,
    this.fotoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'email': email,
      'nomor': nomor,
      'alamat': alamat,
      'fotoPath': fotoPath,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      nama: map['nama'],
      email: map['email'],
      nomor: map['nomor'],
      alamat: map['alamat'],
      fotoPath: map['fotoPath'],
    );
  }
}
