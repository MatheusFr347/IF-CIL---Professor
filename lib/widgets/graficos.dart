import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

// Gráficos simples do IFácil, sem biblioteca externa (app mais leve).
// - GraficoBarras: barras verticais, agrupadas ou não, com toque por grupo.
// - GraficoLinha: uma ou várias linhas; tocar mostra os valores da coluna.
// - BarraProgresso: barra horizontal de 0 a 1.

/// Uma série de dados (ex.: "Matemática" em verde).
class SerieGrafico {
  final String nome;
  final Color cor;

  const SerieGrafico(this.nome, this.cor);
}

/// Um grupo do eixo X (ex.: um aluno), com um valor por série.
class GrupoBarras {
  final String rotulo;
  final List<double> valores;
  final VoidCallback? onTap;

  const GrupoBarras(this.rotulo, this.valores, {this.onTap});
}

/// Barras verticais com o valor escrito em cima (dispensa eixo Y).
class GraficoBarras extends StatelessWidget {
  final List<SerieGrafico> series;
  final List<GrupoBarras> grupos;
  final double maximo;
  final double altura;
  final String Function(double valor) formatar;

  const GraficoBarras({
    super.key,
    required this.series,
    required this.grupos,
    this.maximo = 10,
    this.altura = 150,
    this.formatar = _umaCasa,
  });

  static String _umaCasa(double v) => v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, limites) {
            final porGrupo = limites.maxWidth / grupos.length.clamp(1, 99);
            final largura =
                (porGrupo * 0.7 / series.length).clamp(8.0, 36.0).toDouble();
            return SizedBox(
              height: altura,
              child: Stack(
                children: [
                  const _LinhasDeGrade(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final g in grupos)
                        Expanded(child: _grupo(g, largura)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final g in grupos)
              Expanded(
                child: Text(
                  g.rotulo,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, color: Pallete.textSecondary),
                ),
              ),
          ],
        ),
        if (series.length > 1) ...[
          const SizedBox(height: 10),
          _Legenda(series: series),
        ],
      ],
    );
  }

  Widget _grupo(GrupoBarras g, double largura) {
    const espacoTexto = 20.0; // reservado para o valor em cima da barra
    return InkWell(
      onTap: g.onTap,
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < series.length && i < g.valores.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    formatar(g.valores[i]),
                    style: const TextStyle(
                        fontSize: 10, color: Pallete.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: largura,
                    height: (altura - espacoTexto) *
                        (g.valores[i] / maximo).clamp(0.0, 1.0),
                    decoration: BoxDecoration(
                      color: series[i].cor,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Uma linha do gráfico: nome, cor e um valor por rótulo do eixo X.
class SerieLinha extends SerieGrafico {
  final List<double> valores;

  const SerieLinha(super.nome, super.cor, this.valores);
}

/// Gráfico de linhas (uma ou várias). Mostra a escala à esquerda e, com
/// mais de uma linha, a legenda. Tocar numa coluna mostra os valores dela.
class GraficoLinha extends StatefulWidget {
  final List<String> rotulos;
  final List<SerieLinha> series;
  final double maximo;
  final double altura;
  final String Function(double valor) formatar;

  const GraficoLinha({
    super.key,
    required this.rotulos,
    required this.series,
    this.maximo = 100,
    this.altura = 150,
    required this.formatar,
  });

  @override
  State<GraficoLinha> createState() => _GraficoLinhaState();
}

class _GraficoLinhaState extends State<GraficoLinha> {
  static const _eixo = 30.0; // largura reservada para a escala à esquerda
  int? _selecionado;

  /// "Mai: Polo IFMA 80% · Polo Centro 89%" (com uma linha: "Mai: 80%").
  String _resumo(int i) {
    final valores = [
      for (final s in widget.series)
        if (i < s.valores.length)
          widget.series.length > 1
              ? '${s.nome} ${widget.formatar(s.valores[i])}'
              : widget.formatar(s.valores[i]),
    ];
    return '${widget.rotulos[i]}: ${valores.join('  ·  ')}';
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.rotulos.length;
    final i = _selecionado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.series.length > 1) ...[
          _Legenda(series: widget.series),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 36,
          child: Text(
            i == null ? 'Toque no gráfico para ver os valores.' : _resumo(i),
            maxLines: 2,
            style: TextStyle(
              fontSize: 13,
              fontWeight: i == null ? FontWeight.normal : FontWeight.w600,
              color: i == null ? Pallete.textSecondary : Pallete.textColor,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, limites) => GestureDetector(
            onTapDown: n == 0
                ? null
                : (d) {
                    // Cada rótulo ocupa uma "faixa"; o ponto fica no meio dela.
                    final faixa = (limites.maxWidth - _eixo) / n;
                    final indice = ((d.localPosition.dx - _eixo) / faixa)
                        .floor()
                        .clamp(0, n - 1);
                    setState(() => _selecionado = indice);
                  },
            child: SizedBox(
              height: widget.altura,
              width: double.infinity,
              child: CustomPaint(
                painter: _LinhaPainter(
                  series: widget.series,
                  quantidade: n,
                  maximo: widget.maximo,
                  eixo: _eixo,
                  selecionado: i,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: _eixo),
          child: Row(
            children: [
              for (var r = 0; r < n; r++)
                Expanded(
                  child: Text(
                    widget.rotulos[r],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          r == i ? FontWeight.bold : FontWeight.normal,
                      color: r == i ? Pallete.textColor : Pallete.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LinhaPainter extends CustomPainter {
  final List<SerieLinha> series;
  final int quantidade;
  final double maximo;
  final double eixo;
  final int? selecionado;

  _LinhaPainter({
    required this.series,
    required this.quantidade,
    required this.maximo,
    required this.eixo,
    required this.selecionado,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const margem = 8.0; // para os pontos não serem cortados
    final altura = size.height - 2 * margem;
    final largura = size.width - eixo;
    double y(double v) => margem + altura * (1 - (v / maximo).clamp(0.0, 1.0));

    // Grade com a escala: 0, metade e máximo.
    final grade = Paint()
      ..color = Pallete.borderColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final linha = y(maximo * f);
      canvas.drawLine(Offset(eixo, linha), Offset(size.width, linha), grade);
      _escrever(canvas, (maximo * f).round().toString(), Offset(eixo - 6, linha));
    }
    if (quantidade == 0) return;

    final faixa = largura / quantidade;
    double x(int i) => eixo + faixa * (i + 0.5);

    // Coluna tocada em destaque.
    if (selecionado != null) {
      canvas.drawLine(
        Offset(x(selecionado!), margem),
        Offset(x(selecionado!), size.height - margem),
        Paint()
          ..color = Pallete.textSecondary.withValues(alpha: 0.4)
          ..strokeWidth = 1,
      );
    }

    for (final s in series) {
      final pontos = [
        for (var i = 0; i < s.valores.length && i < quantidade; i++)
          Offset(x(i), y(s.valores[i])),
      ];
      canvas.drawPath(
        Path()..addPolygon(pontos, false),
        Paint()
          ..color = s.cor
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      final preenchido = Paint()..color = s.cor;
      final miolo = Paint()..color = Colors.white;
      for (var i = 0; i < pontos.length; i++) {
        final destaque = i == selecionado;
        canvas.drawCircle(pontos[i], destaque ? 6.5 : 5, preenchido);
        if (!destaque) canvas.drawCircle(pontos[i], 2.5, miolo);
      }
    }
  }

  /// Texto da escala, alinhado à direita do ponto.
  void _escrever(Canvas canvas, String texto, Offset ponto) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: const TextStyle(fontSize: 10, color: Pallete.textSecondary),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(ponto.dx - tp.width, ponto.dy - tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_LinhaPainter antigo) =>
      antigo.series != series ||
      antigo.selecionado != selecionado ||
      antigo.maximo != maximo;
}

/// Barra horizontal de 0 a 1 (presença, nota/10...).
class BarraProgresso extends StatelessWidget {
  final double valor;
  final Color cor;

  const BarraProgresso({
    super.key,
    required this.valor,
    this.cor = Pallete.greenColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: valor.clamp(0.0, 1.0),
        minHeight: 8,
        color: cor,
        backgroundColor: Pallete.borderColor.withValues(alpha: 0.4),
      ),
    );
  }
}

class _LinhasDeGrade extends StatelessWidget {
  const _LinhasDeGrade();

  @override
  Widget build(BuildContext context) {
    final linha = Container(
      height: 1,
      color: Pallete.borderColor.withValues(alpha: 0.6),
    );
    return Positioned.fill(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [linha, linha, linha],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  final List<SerieGrafico> series;

  const _Legenda({required this.series});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      alignment: WrapAlignment.center,
      children: [
        for (final s in series)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: s.cor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text(s.nome, style: TextStyle(fontSize: 12, color: s.cor)),
            ],
          ),
      ],
    );
  }
}
