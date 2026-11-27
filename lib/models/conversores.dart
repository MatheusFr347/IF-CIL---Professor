/// Conversões usadas pelos `fromMap` dos models.
///
/// Quando entrar o Firebase, acrescente aqui o caso do Timestamp:
///   `Timestamp t => t.toDate(),`
/// e nenhum model precisa mudar.
DateTime lerData(Object? valor) => switch (valor) {
      DateTime d => d,
      String s => DateTime.parse(s),
      int ms => DateTime.fromMillisecondsSinceEpoch(ms),
      _ => throw ArgumentError('Data inválida: $valor'),
    };

double lerDouble(Object? valor) => (valor as num?)?.toDouble() ?? 0;

int lerInt(Object? valor) => (valor as num?)?.toInt() ?? 0;
