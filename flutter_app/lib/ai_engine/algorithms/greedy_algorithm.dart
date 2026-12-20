/// ai_engine/algorithms/greedy_algorithm.dart
/// ============================================
/// Greedy Best-First Search solver for 6×6 Chess Endgames.
///
/// Strategy:
/// - Orders the frontier in a binary [MinHeap] strictly by `h(n)`, ignoring
///   accumulated path cost `g(n)`.
/// - Uses a `visited` set and `cameFrom` map to prevent infinite cycles.
/// - Often reaches checkmate rapidly with very few expanded nodes, though
///   the discovered sequence is not guaranteed to be optimal.
library;

import '../base_algorithm.dart';
import '../heuristics.dart';
import '../moves_engine.dart';
import '../search_models.dart';

/// Internal priority-queue entry for Greedy Best-First Search.
class _GreedyNode {
  const _GreedyNode({
    required this.state,
    required this.g,
    required this.h,
    required this.order,
  });

  final BoardState state;
  final double g;
  final double h;
  final int order;
}

/// Greedy Best-First Search using a Min-Heap ordered strictly by `h(n)`.
class GreedyAlgorithm extends SearchAlgorithm {
  /// Creates a [GreedyAlgorithm] solver instance.
  const GreedyAlgorithm();

  @override
  String get id => 'greedy';

  @override
  String get nameEn => 'Greedy Best-First';

  @override
  String get nameAr => 'البحث الجشع (Greedy)';

  @override
  AlgorithmCategory get category => AlgorithmCategory.informed;

  @override
  String get dataStructureEn => 'Min-Heap (by h only)';

  @override
  String get dataStructureAr => 'رتل أولوية حسب h(n) فقط';

  @override
  String get formula => 'f(n) = h(n)';

  @override
  String get timeComplexity => 'O(b^m)';

  @override
  String get spaceComplexity => 'O(b^m)';

  @override
  bool get isComplete => false;

  @override
  bool get isOptimal => false;

  @override
  String get shortDescEn =>
      'Always expands the frontier state with the lowest heuristic h(n), ignoring g(n). '
      'Often finds checkmate very quickly, though the resulting path may be longer than optimal.';

  @override
  String get shortDescAr =>
      'يفتح دائماً الحالة ذات أقل تقدير استدلالي h(n) متجاهلاً التكلفة الفعلية g(n). '
      'يصل غالباً إلى الكش مات بسرعة فائقة، لكنه لا يضمن أقصر مسار ممكن.';

  @override
  ExplainerAnimationType get explainerAnimationType =>
      ExplainerAnimationType.greedyHeuristicWave;

  @override
  SearchResult solve(
    BoardState start, {
    int maxNodes = 50000,
    int maxDepth = 40,
    BlackPolicy blackPolicy = BlackPolicy.centerSeeking,
  }) {
    final telemetry = SearchTelemetry();
    final invalid = validateStart(start, telemetry);
    if (invalid != null) return invalid;

    // === YOUR SEARCH LOGIC HERE ===
    final openHeap = MinHeap<_GreedyNode>((a, b) {
      final byH = a.h.compareTo(b.h);
      if (byH != 0) return byH;
      return a.order.compareTo(b.order);
    });

    var sequence = 0;
    final h0 = endgameHeuristic(start);
    openHeap.add(_GreedyNode(state: start, g: 0.0, h: h0, order: sequence++));

    final visited = <BoardState>{start};
    final cameFrom = <BoardState, (BoardState, SuccessorTransition)>{};

    while (openHeap.isNotEmpty) {
      if (telemetry.expandedNodes >= maxNodes) {
        return buildNodeCapResult(telemetry);
      }

      final currentNode = openHeap.removeFirst();
      final current = currentNode.state;

      telemetry.recordExpansion(
        current,
        frontierSize: openHeap.length,
        g: currentNode.g,
        h: currentNode.h,
        f: currentNode.h,
      );

      if (MovesEngine.isCheckmate(current)) {
        final steps = reconstructPath(
          goalState: current,
          cameFrom: cameFrom,
        );
        return buildSolvedResult(telemetry, steps);
      }

      if (currentNode.g >= maxDepth) continue;

      for (final edge in MovesEngine.getSuccessors(
        current,
        blackPolicy: blackPolicy,
      )) {
        final next = edge.nextState;

        if (edge.isCheckmate || MovesEngine.isCheckmate(next)) {
          cameFrom[next] = (current, edge);
          telemetry.recordGeneration();
          final steps = reconstructPath(
            goalState: next,
            cameFrom: cameFrom,
          );
          return buildSolvedResult(telemetry, steps);
        }

        if (visited.add(next)) {
          cameFrom[next] = (current, edge);
          final nextH = endgameHeuristic(next);
          openHeap.add(
            _GreedyNode(
              state: next,
              g: currentNode.g + edge.stepCost,
              h: nextH,
              order: sequence++,
            ),
          );
          telemetry.recordGeneration();
        }
      }
    }

    return buildFailedResult(
      telemetry,
      message:
          'Greedy Best-First exhausted reachable states without finding checkmate.',
    );
  }
}
