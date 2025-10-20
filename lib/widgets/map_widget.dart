import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xml/xml.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MapWidget extends StatefulWidget {
  final void Function(String stateId) onStateTap;
  const MapWidget({super.key, required this.onStateTap});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  String? _svg;
  double _svgWidth = 611.86; // defaults from svg
  double _svgHeight = 695.70;
  final Map<String, Path> _paths = {};

  @override
  void initState() {
    super.initState();
    _loadSvg();
  }

  Future<void> _loadSvg() async {
    final svgString = await rootBundle.loadString('assets/india.svg');
    final doc = XmlDocument.parse(svgString);
    final svgEl = doc.findElements('svg').first;
    final widthAttr = svgEl.getAttribute('width');
    final heightAttr = svgEl.getAttribute('height');
    if (widthAttr != null) _svgWidth = double.tryParse(widthAttr) ?? _svgWidth;
    if (heightAttr != null) _svgHeight = double.tryParse(heightAttr) ?? _svgHeight;

    // We will not parse path d to real Path (needs path_parsing). Instead, do simple hit boxes using bounds if available.
    // Fallback: use names only via GestureDetector and rely on approximate regions using positions.
    // To still render nicely, use flutter_svg below.

    setState(() => _svg = svgString);
  }

  void _onTapDown(TapDownDetails details, Size size) {
    if (_svg == null) return;
    final local = details.localPosition;
    final scaleX = _svgWidth == 0 ? 1.0 : size.width / _svgWidth;
    final scaleY = _svgHeight == 0 ? 1.0 : size.height / _svgHeight;
    final nx = local.dx / size.width;
    final ny = local.dy / size.height;

    // Approximate regions based on normalized coordinates
    String? stateId;
    if (nx > 0.28 && nx < 0.48 && ny > 0.42 && ny < 0.60) {
      stateId = 'IN-MAHARASHTRA';
    } else if (nx > 0.18 && nx < 0.34 && ny > 0.36 && ny < 0.52) {
      stateId = 'IN-GUJARAT';
    } else if (nx > 0.52 && nx < 0.70 && ny > 0.34 && ny < 0.52) {
      stateId = 'IN-WEST-BENGAL';
    } else if (nx > 0.38 && nx < 0.56 && ny > 0.64 && ny < 0.82) {
      stateId = 'IN-KARNATAKA';
    } else if (nx > 0.60 && nx < 0.80 && ny > 0.64 && ny < 0.82) {
      stateId = 'IN-TAMIL-NADU';
    }

    if (stateId != null) {
      widget.onStateTap(stateId);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_svg == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: (d) => _onTapDown(d, Size(constraints.maxWidth, constraints.maxHeight)),
          child: ColoredBox(
            color: Colors.white,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: _svgWidth,
                height: _svgHeight,
                child: SvgPicture.string(_svg!),
              ),
            ),
          ),
        );
      },
    );
  }
}
