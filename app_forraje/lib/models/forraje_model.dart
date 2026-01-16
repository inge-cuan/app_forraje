class Forraje {
  final int? id;
  final String tipoForraje;
  final int numeroMuestreo;
  final double pesoConstanteBolsa;
  final double muestraForrajeVerde;
  final double muestraForrajeSMS;
  final double muestraForrajeConstante;
  final String? observaciones;
  final DateTime fechaRegistro;

  Forraje({
    this.id,
    required this.tipoForraje,
    required this.numeroMuestreo,
    required this.pesoConstanteBolsa,
    required this.muestraForrajeVerde,
    required this.muestraForrajeSMS,
    required this.muestraForrajeConstante,
    this.observaciones,
    required this.fechaRegistro,
  });

  // Convertir a JSON para almacenamiento
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tipoForraje': tipoForraje,
      'numeroMuestreo': numeroMuestreo,
      'pesoConstanteBolsa': pesoConstanteBolsa,
      'muestraForrajeVerde': muestraForrajeVerde,
      'muestraForrajeSMS': muestraForrajeSMS,
      'muestraForrajeConstante': muestraForrajeConstante,
      'observaciones': observaciones,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }

  // Convertir desde JSON
  factory Forraje.fromJson(Map<String, dynamic> json) {
    return Forraje(
      id: json['id'] as int?,
      tipoForraje: json['tipoForraje'] as String,
      numeroMuestreo: json['numeroMuestreo'] as int,
      pesoConstanteBolsa: (json['pesoConstanteBolsa'] as num).toDouble(),
      muestraForrajeVerde: (json['muestraForrajeVerde'] as num).toDouble(),
      muestraForrajeSMS: (json['muestraForrajeSMS'] as num).toDouble(),
      muestraForrajeConstante:
          (json['muestraForrajeConstante'] as num).toDouble(),
      observaciones: json['observaciones'] as String?,
      fechaRegistro: DateTime.parse(json['fechaRegistro'] as String),
    );
  }
}
