class Aviso {
  final int id;
  final String titulo;
  final String detalle;

  Aviso({
    required this.id,
    required this.titulo,
    required this.detalle,
  });

  factory Aviso.fromJson(Map<String, dynamic> json) {
    return Aviso(
      id: json['id'] as int,
      titulo: json['title'] as String,
      detalle: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': titulo,
        'body': detalle,
      };
}
