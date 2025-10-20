// lib/map_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'svg_map_loader.dart';

class SimpleInteractiveMap extends StatefulWidget {
  final SvgMapData mapData;
  final Map<String, Color> stateColors;
  final Function(String) onStateTap;

  const SimpleInteractiveMap({
    super.key,
    required this.mapData,
    required this.stateColors,
    required this.onStateTap,
  });

  @override
  State<SimpleInteractiveMap> createState() => _SimpleInteractiveMapState();
}

class _SimpleInteractiveMapState extends State<SimpleInteractiveMap> {
  final Map<String, GlobalKey> _stateKeys = {};
  final Map<String, Rect> _stateBounds = {};

  @override
  void initState() {
    super.initState();
    // Initialize keys for each state
    for (final state in widget.mapData.states) {
      _stateKeys[state.id] = GlobalKey();
    }
  }

  void _onTapDown(TapDownDetails details) {
    final renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);

    // Simple coordinate-based mapping (you'll need to calibrate this)
    final stateId = _findStateAtPosition(localPosition);
    if (stateId != null) {
      widget.onStateTap(stateId);
    }
  }

  String? _findStateAtPosition(Offset position) {
    // This is a simplified approach. In a real app, you'd need to:
    // 1. Parse the SVG path data and check if point is in path
    // 2. Or pre-calculate bounding boxes for each state
    // 3. Or use a hit-testing service

    // For demo purposes, we'll use a simple coordinate mapping
    // You'll need to calibrate these coordinates based on your SVG

    final normalizedX = position.dx / widget.mapData.width;
    final normalizedY = position.dy / widget.mapData.height;

    // Example coordinate mappings (you need to adjust these)
    if (normalizedX > 0.3 && normalizedX < 0.5 && normalizedY > 0.4 && normalizedY < 0.6) {
      return 'IN-MH'; // Maharashtra
    } else if (normalizedX > 0.5 && normalizedX < 0.7 && normalizedY > 0.3 && normalizedY < 0.5) {
      return 'IN-WB'; // West Bengal
    } else if (normalizedX > 0.2 && normalizedX < 0.4 && normalizedY > 0.2 && normalizedY < 0.4) {
      return 'IN-GJ'; // Gujarat
    } else if (normalizedX > 0.4 && normalizedX < 0.6 && normalizedY > 0.6 && normalizedY < 0.8) {
      return 'IN-KA'; // Karnataka
    } else if (normalizedX > 0.6 && normalizedX < 0.8 && normalizedY > 0.6 && normalizedY < 0.8) {
      return 'IN-TN'; // Tamil Nadu
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      child: Container(
        color: Colors.white,
        child: SvgPicture.asset(
          'assets/india.svg',
          width: widget.mapData.width,
          height: widget.mapData.height,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}