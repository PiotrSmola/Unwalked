import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/city.dart';
import '../domain/graph.dart';
import 'journal.dart';

/// Only metadata is resident for inactive cities.
class PackedCity implements Area {
  PackedCity(this.city, this.metadata) {
    final m = jsonDecode(metadata);
    require(m['id'] == city.name && '${m['id']}@${m['revision']}' == key);
    bytes = m['bytes'];
  }
  final City city;
  final String metadata;
  @override
  late final int bytes;
  @override
  String get key => city.key;
  @override
  bool get isDemo => false;
}

Future<List<Area>> readAtlas() async {
  final sample = Graph.demo(
    await rootBundle.loadString('assets/spacer-demo.json'),
  );
  final catalog = <Area>[sample];
  for (final city in [
    City.rzeszow,
    ...City.values.where((e) => e != City.rzeszow),
  ]) {
    try {
      final metadata = await rootBundle.loadString(
        '${city.folder}/manifest.json',
      );
      catalog.add(PackedCity(city, metadata));
    } catch (_) {
      // A damaged package should not prevent access to other areas.
      continue;
    }
  }
  return catalog;
}

Future<Graph> openArea(Area area) async {
  if (area is Graph) return area;
  final pack = area as PackedCity;
  final data = await rootBundle.load('${pack.city.folder}/graph.json');
  return compute(_decode, (
    pack.metadata,
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  ));
}

Graph _decode((String, Uint8List) source) => Graph.city(source.$1, source.$2);

/// Restore validates all referenced edges but never needs every graph in RAM.
Future<Journal> previewBackup(String source, List<Area> areas) async {
  final log = await compute(_parse, source);
  for (final area in areas) {
    final entries = log.records.where((e) => e.walk.area == area.key);
    if (entries.isEmpty && !log.prefs.containsKey('closed.${area.key}')) {
      continue;
    }
    final g = await openArea(area);
    require(log.closed(g).every(g.edges.containsKey));
    for (final e in entries) {
      require(e.path.every(g.edges.containsKey));
    }
  }
  return log;
}

Journal _parse(String text) => Journal.preview(text, []);
