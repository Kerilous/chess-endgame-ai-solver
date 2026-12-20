/// ai_engine/algorithms/hill_climbing_algorithm.dart
/// ===================================================
/// Steepest-Ascent Hill Climbing (with Random Restarts) for 6×6 Chess Endgames.
///
/// Strategy:
/// - Maintains only the current state (`O(1)` frontier memory), always moving
///   to an unvisited neighbor that minimizes `h(n')` (allowing sideways plateau
///   steps where `minH <= currentH` and breaking ties via deterministic `Random(7)`).
/// - Performs up to 8 restarts when trapped in a local minimum or step limit.
/// - Incomplete and non-optimal, clearly demonstrating local-search trade-offs.
library;

import 'dart:math' as math;

import '../base_algorithm.dart';
import '../heuristics.dart';
import '../moves_engine.dart';
import '../search_models.dart';

/// Steepest-Ascent Hill Climbing with random tie-breaking and 8 restarts.
class HillClimbingAlgorithm extends SearchAlgorithm {
  /// Creates a [HillClimbingAlgorithm] solver instance.
  const HillClimbingAlgorithm();

  static const int _maxRestarts = 8;

  @override
  String get id => 'hill_climbing';

  @override
  String get nameEn => 'Hill Climbing';

  @override
  String get nameAr => 'تسلق التل (Hill Climbing)';

  @override
  AlgorithmCategory get category => AlgorithmCategory.localSearch;

  @override
  String get dataStructureEn => 'Current State Only (8 Restarts)';

  @override
  String get dataStructureAr => 'الحالة الحالية فقط (8 محاولات)';

  @override
  String get formula => 'argmin h(n′)';

  @override
  String get timeComplexity => 'O(k · b · m)';

  @override
  String get spaceComplexity => 'O(1)';

  @override
  bool get isComplete => false;

  @override
  bool get isOptimal => false;

  @override
  String get shortDescEn =>
      'Steepest-ascent local search keeping only the current state with up to 8 random restarts. '
      'Uses constant O(1) frontier memory, but can get trapped in heuristic local minima or plateaus.';

  @override
  String get shortDescAr =>
      'بحث محلي يختار أفضل نقلة مجاورة محتفظاً بالحالة الحالية فقط مع 8 محاولات إعادة تشغيل. '
      'يستخدم ذاكرة ثابتة O(1)، لكنه قد يتعثر عند القمم المحلية أو الهضاب الاستدلالية.';

  @override
  ExplainerAnimationType get explainerAnimationType =>
      ExplainerAnimationType.hillClimbingCurve;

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
    final rng = math.Random(7);
    telemetry.updateMaxFrontier(1);

    for (var restart = 0; restart < _maxRestarts; restart++) {
      var current = start;
      var currentH = endgameHeuristic(current);
      final visited = <BoardState>{start};
      final pathTransitions = <SuccessorTransition>[];

      for (var step = 0; step < maxDepth; step++) {
        if (telemetry.expandedNodes >= maxNodes) {
          return buildNodeCapResult(telemetry);
        }

        telemetry.recordExpansion(
          current,
          frontierSize: 1,
          g: step.toDouble(),
          h: currentH,
          f: currentH,
        );

        if (MovesEngine.isCheckmate(current)) {
          final steps = buildStepsFromTransitions(
            pathTransitions,
            heuristicFn: endgameHeuristic,
          );
          return buildSolvedResult(telemetry, steps);
        }

        final successors = MovesEngine.getSuccessors(
          current,
          blackPolicy: blackPolicy,
        );
        telemetry.recordGeneration(successors.length);

        // Immediate checkmate check among neighbors.
        for (final transition in successors) {
          if (transition.isCheckmate) {
            pathTransitions.add(transition);
            final steps = buildStepsFromTransitions(
              pathTransitions,
              heuristicFn: endgameHeuristic,
            );
            return buildSolvedResult(telemetry, steps);
          }
        }

        // Filter unvisited neighbors (avoids 2-cycles) and select minimum h(n').
        var minH = double.infinity;
        final bestNeighbors = <SuccessorTransition>[];

        for (final transition in successors) {
          final next = transition.nextState;
          if (visited.contains(next)) continue;

          final nextH = endgameHeuristic(next);
          if (nextH < minH) {
            minH = nextH;
            bestNeighbors
              ..clear()
              ..add(transition);
          } else if (nextH == minH) {
            bestNeighbors.add(transition);
          }
        }

        // Stuck in a local minimum or dead end: abandon this restart.
        if (bestNeighbors.isEmpty || minH > currentH) {
          break;
        }

        // Pick randomly among best-h ties (allowing plateau moves minH <= currentH).
        final chosen = bestNeighbors[rng.nextInt(bestNeighbors.length)];
        pathTransitions.add(chosen);
        visited.add(chosen.nextState);
        current = chosen.nextState;
        currentH = minH;
      }
    }

    return buildFailedResult(
      telemetry,
      errorCode: 'LOCAL_MINIMUM',
      message:
          'Hill Climbing got trapped in a local minimum/plateau after $_maxRestarts restarts.',
    );
  }
}
