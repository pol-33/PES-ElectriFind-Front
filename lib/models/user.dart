
class User {
  int id;
  String email;
  String name;
  String foto;
  String password;
  int punts;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.password,
    required this.punts,
    required this.foto,
  });

 

  static User fromJson(Map<String, dynamic> json) {
    int id = json['id'];
    String email = json['email'];
    String name = json['name'];
    String password = json['password'];
    String foto = json['foto'];
    int punts = json['punts'];
    return User(
      id: id,
      email: email,
      name: name,
      password: password,
      punts: punts,
      foto: foto,
    );
  }
}