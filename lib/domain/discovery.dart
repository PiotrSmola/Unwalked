typedef Score = ({int fresh, int total, int explored});

Score score(Map<String, dynamic> map, String route) {
  final edges = map['edges'] as List;
  final nodes = map['candidates'][route]['nodes'] as List;
  final ids = <String>{};
  for (int i = 1; i < nodes.length; i++) {
    final pair = [nodes[i - 1] as String, nodes[i] as String]..sort();
    ids.add(pair.join());
  }
  var fresh = 0, total = 0, explored = 0;
  for (final edge in edges) {
    final length = edge['length_m'] as int;
    total += length;
    if (edge['visited'] == true) {
      explored += length;
    } else if (ids.contains(edge['id'])) {
      fresh += length;
    }
  }
  return (fresh: fresh, total: total, explored: explored + fresh);
}
