// lib/svg_map_loader.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:xml/xml.dart';

class StateInfo {
  final String id;
  final String title;
  final String pathData;

  StateInfo({
    required this.id,
    required this.title,
    required this.pathData,
  });
}

class SvgMapData {
  final double width;
  final double height;
  final List<StateInfo> states;

  SvgMapData({
    required this.width,
    required this.height,
    required this.states,
  });
}

class SvgMapLoader {
  static Future<SvgMapData> loadMap() async {
    try {
      final svgString = await rootBundle.loadString('assets/india.svg');
      final document = XmlDocument.parse(svgString);
      final svgElement = document.findElements('svg').first;

      // Get dimensions
      final width = double.parse(svgElement.getAttribute('width') ?? '611.85999');
      final height = double.parse(svgElement.getAttribute('height') ?? '695.70178');

      // Parse states
      final pathElements = svgElement.findAllElements('path').toList();
      final states = <StateInfo>[];

      for (final pathElement in pathElements) {
        final id = pathElement.getAttribute('id') ?? '';
        final title = pathElement.getAttribute('title') ?? '';
        final pathData = pathElement.getAttribute('d') ?? '';

        // Skip Delhi and Goa
        if (id == 'IN-DL' || id == 'IN-GA') continue;

        if (id.isNotEmpty && pathData.isNotEmpty) {
          states.add(StateInfo(
            id: id,
            title: title,
            pathData: pathData,
          ));
        }
      }

      return SvgMapData(
        width: width,
        height: height,
        states: states,
      );
    } catch (e) {
      print('Error loading SVG map: $e');
      rethrow;
    }
  }
}