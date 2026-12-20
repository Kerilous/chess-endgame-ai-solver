# دليل المذاكرة والمناقشة النهائية — مشروع محلل نهايات الشطرنج AI 6×6

> **مرجع شامل ودقيق ومطابق 100% للكود الفعلي في `flutter_app/lib/ai_engine/`** — مُعدّ لتجهيز الفريق لمناقشة المعيد والدكتورة في الأسبوع ١٤ (Viva Defense & Final Study Guide).

---

## القسم ١: خريطة التطبيق السريعة (Quick UI & App Map)

> نظرة سريعة ومختصرة على ملفات التطبيق خارج محرك الذكاء الاصطناعي حتى يعرف كل عضو مكان كل شاشة دون إطالة.

### ١.١ نقطة التشغيل والجذر (`lib/`)
| الملف | الوظيفة في سطر واحد |
| :--- | :--- |
| `lib/main.dart` | يُهيّئ الخطوط للعمل دون إنترنت ويُطلق `ChessAiSolverApp` داخل `ProviderScope`. |
| `lib/app.dart` | يبني `MaterialApp` ويربط اللغة الديناميكية (`AR` RTL / `EN` LTR) والسمة الداكنة بشاشة `WorkspaceScreen`. |

### ١.٢ النواة المشتركة والتصميم والترجمة (`lib/core/`)
| المجلد | الملف | الوظيفة في سطر واحد |
| :--- | :--- | :--- |
| `core/theme` | `app_colors.dart` | يُعرّف لوحة الألوان الداكنة (Cyber-Slate والنيون الخافت) وألوان فئات الخوارزميات. |
| `core/theme` | `app_theme.dart` | يبني `ThemeData` وتنسيقات الخطوط (`Cairo`، `Plus Jakarta Sans`، `JetBrains Mono`) دون اتصال. |
| `core/theme` | `glass_decorations.dart` | يوفّر أنماط البطاقات الزجاجية، شارات الحالة، وإطار الرقعة المتوهج عند الكش مات. |
| `core/theme` | `theme.dart` | ملف تصدير موحّد (barrel) يجمع ملفات مجلد `core/theme`. |
| `core/l10n` | `app_localizations.dart` | يحتوي قاموس `AppStrings` الثنائي (AR/EN) ودالتي الشرح الذكي `buildTacticalStory` و`buildBenchmarkTakeaway`. |
| `core/widgets` | `ambient_background.dart` | يرسم الخلفية الداكنة ذات الإضاءات الشعاعية الناعمة في زوايا الشاشة. |
| `core/widgets` | `glass_card.dart` | يوفّر حاوية `GlassCard` الزجاجية وشارة الترقيم `StepBadge` المستخدمة في كل اللوحات. |
| `core/widgets` | `neon_button.dart` | يُوحّد أزرار التفاعل (`NeonButton`) بأربع درجات لونية (`Amber`, `Cyan`, `Violet`, `Ghost`). |
| `core/widgets` | `animated_metric_chip.dart` | يعرض أرقام الأداء بعدّ تصاعدي سلس داخل شرائح `AnimatedMetricChip` وبطاقات `AnimatedMetricCard`. |
| `core/widgets` | `scanning_loader.dart` | يعرض مؤشر الرادار المتحرك `AiScanningOverlay` وشريط التحميل `ShimmerBar` أثناء عمل الـ Isolate. |
| `core/widgets` | `core_widgets.dart` | ملف تصدير موحّد لكل الودجات المشتركة في `core/widgets`. |

### ١.٣ إدارة الحالة (`lib/core/providers/`)
| الملف | الوظيفة في سطر واحد |
| :--- | :--- |
| `app_settings_provider.dart` | يحفظ اللغة (`ar`/`en`)، وتفعيل الرؤية التكتيكية، وسياسة الأسود `BlackPolicy`، وحد العقد `maxNodes`. |
| `board_setup_provider.dart` | يدير إعداد الرقعة التفاعلي (تبديل النهايات، النقر، السحب والإفلات، تخصيص `CUSTOM`، والتحقق اللحظي). |
| `solver_provider.dart` | يختار الخوارزمية ديناميكياً من `AlgorithmRegistry` ويُشغّلها في الخلفية عبر `AiEngineRunner.solveInBackground`. |
| `playback_provider.dart` | يدير التشغيل المرحلي لمسار الحل (`first`/`prev`/`next`/`last`/`scrubTo`/`toggleAutoPlay`) وسرعة العرض. |
| `benchmark_provider.dart` | يُنفّذ مقارنة جميع الخوارزميات عبر `benchmarkAllInBackground` ويسمح بتحميل أي حل فائز للمعاينة. |
| `providers.dart` | ملف تصدير موحّد لجميع مزوّدات Riverpod في التطبيق. |

### ١.٤ وحدات الميزات والواجهات (`lib/features/`)
| المجلد | الملف | الوظيفة في سطر واحد |
| :--- | :--- | :--- |
| `board_setup` | `chess_piece_svgs.dart` | يرسم أيقونات SVG المضمنة للقطع الخمس (`WK`, `WQ`, `WR`, `WB`, `BK`) داخل `ChessPieceToken`. |
| `board_setup` | `tactical_overlay_layer.dart` | `CustomPainter` يُبرز مربعات سيطرة الأبيض، نقاط هروب الأسود النابضة، وحلقة الكش/المات. |
| `board_setup` | `move_arrow_overlay.dart` | `CustomPainter` يرسم سهماً متقطعاً متحركاً بين مربع الانطلاق والوصول مع موجة دائرية عند الهدف. |
| `board_setup` | `chess_board_widget.dart` | يعرض الرقعة التفاعلية 6×6 داخل `Directionality(textDirection: TextDirection.ltr)` مع انزلاق سلس بـ `AnimatedPositioned`. |
| `board_setup` | `board_setup_panel.dart` | لوحة الخطوة ١ لاختيار نوع النهاية (`KRK`/`KQK`/`KRRK`/`KRBK`/`CUSTOM`) والأوضاع الجاهزة والعشوائية. |
| `board_setup` | `board_setup.dart` | ملف تصدير موحّد لوحدة إعداد الرقعة. |
| `solver` | `algorithm_selector_panel.dart` | لوحة الخطوة ٢ التي تقرأ الخوارزميات السبع تلقائياً من `AlgorithmRegistry.all` وتُطلق الحل أو المقارنة. |
| `solver` | `solver.dart` | ملف تصدير موحّد لوحدة اختيار الخوارزمية. |
| `playback` | `playback_bar.dart` | شريط الخطوة ٣ للتنقل بين النقلات وضبط السرعة واستعراض شرائط التدوين الجبري. |
| `playback` | `playback_keyboard_scope.dart` | يربط اختصارات لوحة المفاتيح (`←`, `→`, `Space`, `Home`, `End`) بالتحكم في التشغيل. |
| `playback` | `playback.dart` | ملف تصدير موحّد لوحدة التشغيل المرحلي. |
| `explainer` | `algorithm_explainer_painter.dart` | `CustomPainter` يُقدّم 8 رسوم متحركة تشرح طريقة عمل كل خوارزمية (`bfs`, `dfs`, `ids`, `ucs`, `astar`, `greedy`, `idaStar`, `hillClimbing`). |
| `explainer` | `algorithm_explainer_card.dart` | بطاقة تعليمية تجمع الرسم المتحرك مع بنية البيانات والمعادلة وتعقيد الزمن والذاكرة. |
| `explainer` | `explainer.dart` | ملف تصدير موحّد لوحدة الشرح المتحرك. |
| `telemetry` | `tactical_story_card.dart` | يعرض التحليل التكتيكي المقروء لكل نقلة من مخرجات `buildTacticalStory`. |
| `telemetry` | `heuristic_inspector_card.dart` | مفتش التقدير الحي (`g(n)`, `h(n)`, `f(n)`، بُعد الحافة، الاقتراب من المات) ومقاييس التشغيل. |
| `telemetry` | `telemetry.dart` | ملف تصدير موحّد لوحدة القياس والتحليل. |
| `benchmark` | `benchmark_bar_chart.dart` | رسم بياني أفقي متحرك يقارن العقد والزمن وتكلفة المسار نسبياً بين الخوارزميات السبع. |
| `benchmark` | `benchmark_dashboard.dart` | لوحة الخطوة ٤ التي تعرض الفائزين الثلاثة والملخص التحليلي وجدول المقارنة التفاعلي. |
| `benchmark` | `benchmark.dart` | ملف تصدير موحّد لوحدة المقارنة. |
| `workspace` | `top_app_bar.dart` | الشريط العلوي الذي يضم عنوان التطبيق، زر الرؤية التكتيكية، مبدّل اللغة `AR | EN`، وزر الدليل. |
| `workspace` | `guide_modal.dart` | نافذة منبثقة تشرح للمستخدم خطوات استخدام التطبيق في 6 نقاط موجزة. |
| `workspace` | `workspace_screen.dart` | الشاشة الرئيسية المتجاوبة (عمودان لسطح المكتب والتابلت، و٣ تبويبات للهواتف). |

---

## القسم ٢: الأساس الأكاديمي للمشروع (Academic Core — Ready for Viva & Report)

### ٢.١ نوع الوكيل الذكي (Intelligent Agent Type)
الوكيل في مشروعنا هو **Goal-Based Problem-Solving Agent (وكيل حلّال مشكلات قائم على الهدف)** (مع دعم البحث الموجّه Informed / Heuristic Search).
- **لماذا ينتمي تحديداً لهذه الفئة؟**
  - لأنه لا يعتمد على قاعدة ردّ فعل فورية (`if-then` مثل Simple Reflex Agent)، بل يمتلك **نموذجاً داخلياً لبيئة الرقعة** (`MovesEngine.applyMove` و`MovesEngine.getSuccessors`) ويُخطّط لتسلسل من النقلات المستقبليّة عبر شجرة بحث حتى يحقق **هدفاً صريحاً ومحدّداً** هو الكش مات (`MovesEngine.isCheckmate(state) == true`).
  - كما أن الوكيل لا يوازن بين درجات رضا متنافسة (مثل Utility-Based Agent)، بل يبحث عن مسار يحقق الهدف بأقل عدد من النقلات (`solutionCost`).

### ٢.٢ نموذج PEAS للوكيل الذكي
| العنصر (PEAS) | الوصف الدقيق في مشروعنا (6×6 Chess Endgame) |
| :--- | :--- |
| **P — Performance Measure**<br>(مقياس الأداء) | ١) الوصول إلى كش مات قانوني (`SearchStatus.solved`).<br>٢) تقليل تكلفة الحل `solutionCost` (عدد نقلات الأبيض حتى المات).<br>٣) تقليل العقد المفتوحة `expandedNodes` وزمن التنفيذ `executionTimeMs` وذروة الذاكرة `maxFrontierSize`. |
| **E — Environment**<br>(البيئة وخصائصها الست) | رقعة شطرنج `6×6` (`a6` إلى `f1`) تحتوي على قطع الأبيض والملك الأسود:<br>• **Fully Observable (مرئية بالكامل):** مواقع كل القطع مكشوفة في `BoardState`.<br>• **Deterministic (حتمية):** لكل نقلة أبيض ردُّ ملك أسود حتميّ محسوب بـ `chooseBlackKingMove` دون عشوائية.<br>• **Sequential (تتابعية):** كل نقلة تغيّر الرقعة وتؤثر مباشرةً في كل النقلات اللاحقة.<br>• **Static (ثابتة):** الرقعة لا تتغيّر أثناء تفكير الخوارزمية.<br>• **Discrete (متقطّعة):** عدد محدود ومنتهٍ من المربعات (`36`) والحالات والنقلات.<br>• **Single-Agent (أحادي الوكيل):** رغم أنه شطرنج، فإن خصمنا الأسود مُبرمَج بسياسة حتمية ثابتة (`centerSeeking` أو `evasive`) مدمجة داخل دالة الانتقال `getSuccessors`، فيُعامل كجزء من البيئة لا كوكيل منافس مستقل! |
| **A — Actuators**<br>(المُنفّذات) | تنفيذ نقلة بيضاء قانونية `ChessMove` (تحريك الملك أو الرُخ أو الوزير أو الفيل) لإنتاج `BoardState` جديدة. |
| **S — Sensors**<br>(المستشعرات) | قراءة كائن الحالة `BoardState` (مواقع القطع في `pieces`، حجم الرقعة `boardSize = 6`، والدور `turn`) وفحص قواعد `MovesEngine`. |

### ٢.٣ صياغة المشكلة (Problem Formulation)
| مكوّن الصياغة | الصياغة الدقيقة والمربوطة بالكود |
| :--- | :--- |
| **Initial State**<br>(الحالة الابتدائية) | أي كائن `BoardState` قانوني يجتاز `MovesEngine.validatePosition(start)`: القطع داخل `0..5`، لا تداخل، ملك واحد لكل طرف، `chebyshevDistance(WK, BK) > 1`، الأسود ليس في كش مبدئياً، وتتوفر مادة كافية للكش مات (`hasSufficientMatingMaterial`). |
| **State Space**<br>(فضاء الحالات) | جميع توزيعات القطع القانونية على رقعة `6×6`؛ يُزال التكرار المتماثل (مثل تبديل الرُخّين في `KRRK`) عبر الترتيب القياسي `_canonicalize` والمفتاح `BoardState.stateKey`. |
| **Actions & Transition Model**<br>(الأفعال ونموذج الانتقال) | `MovesEngine.getSuccessors(state, blackPolicy: ...)` تربط كل نقلة بيضاء قانونية من `getWhiteMoves(state)` إما بكش مات فوري (`blackMove == null`) أو برد الملك الأسود الحتمي من `chooseBlackKingMove(midState)` لإنتاج `SuccessorTransition` واحد، مع قصّ المآزق (Stalemate أو فقدان مادة المات). |
| **Goal Test**<br>(اختبار الهدف) | `MovesEngine.isCheckmate(state)` — تتحقق عندما يكون `isCheck(state) == true` و`getBlackKingMoves(state).isEmpty` (مع تفعيل أشعة X-ray عبر `ignoreBlackKing: true`). |
| **Path Cost**<br>(تكلفة المسار) | تكلفة موحّدة `stepCost = 1.0` لكل دور أبيض كامل (نقلة أبيض + رد أسود)؛ فتكون `g(n)` هي عدد نقلات الأبيض حتى الحالة `n`. |
| **Heuristic Function $h(n)$**<br>(الدالة الاستدلالية) | `endgameHeuristic(state)`: تعيد `0.0` عند الكش مات، ولنهايات قطعة ثقيلة واحدة (`KRK`/`KQK`) تحسب `max(1, d_edge + 1, ⌈(d_kings - 1) / 2⌉)`، وللنهايات متعددة القطع (`KRRK`/`KRBK`/`Custom`) تعيد `1.0` كحد أدنى مقبول (Admissible). |

### ٢.٤ جدول المقارنة النظري للخوارزميات السبع (7-Algorithm Master Table)
| الخوارزمية (`id`) | الفئة (`AlgorithmCategory`) | بنية البيانات (`dataStructure`) | قاعدة التقييم / التوسيع (`formula`) | تعقيد الزمن | تعقيد الذاكرة | Complete (مكتملة) | Optimal (مثلى) |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **BFS** (`bfs`) | Uninformed | `Queue<(BoardState, int)>` (FIFO) | `level(n) = depth(n)` | `O(b^d)` | `O(b^d)` | نعم ✓ | نعم ✓ |
| **DFS** (`dfs`) | Uninformed | `List<(BoardState, int)>` (LIFO + `depthCap <= 16`) | `LIFO expansion ≤ depthCap` | `O(b^m)` | `O(b · m)` | لا ✗ | لا ✗ |
| **IDS** (`ids`) | Uninformed | Depth-Limited Stack (`onPath` + `pathTransitions`) | `DLS(l = 1, 2, …, d)` | `O(b^d)` | `O(b · d)` | نعم ✓ | نعم ✓ |
| **Greedy Best-First** (`greedy`) | Informed | `MinHeap<_GreedyNode>` (حسب `h` فقط) | `f(n) = h(n)` | `O(b^m)` | `O(b^m)` | لا ✗ | لا ✗ |
| **A\*** (`astar`) | Informed | `MinHeap<_AStarNode>` (حسب `f` ثم `h`) | `f(n) = g(n) + h(n)` | `O(b^d)` | `O(b^d)` | نعم ✓ | نعم ✓ |
| **IDA\*** (`ida_star`) | Memory-Bounded | f-Threshold DFS Stack (`onPath` + `pathTransitions`) | `f(n) = g(n) + h(n) ≤ limit` | `O(b^d)` | `O(b · d)` | نعم ✓ | نعم ✓ |
| **Hill Climbing** (`hill_climbing`) | Local Search | الحالة الحالية فقط + 8 محاولات (`Random(7)`) | `argmin h(n′)` | `O(k · b · m)` | `O(1)` | لا ✗ | لا ✗ |

> **ملاحظة رموز التعقيد:** `b` = معامل التفرع (Branching Factor)، `d` = عمق أقصر حل أمثل، `m` = أقصى عمق لشجرة البحث، `k` = عدد محاولات إعادة التشغيل (`8` في `HillClimbingAlgorithm`).

---

## القسم ٣: التشريح التفصيلي لمحرك الذكاء الاصطناعي (`lib/ai_engine/`)

هذا المجلد مكتوب بـ **100% Pure Dart** (صفر استيرادات لـ `package:flutter`)، مما يسمح بتشغيله بأمان داخل `Isolate.run(...)` واختباراته المستقلة دون أي اعتماد على واجهة المستخدم.

### ٣.١ دورة حياة البحث (Search Lifecycle Flow)
```text
┌───────────────────┐
│  BoardState start │  (وضع ابتدائي من الواجهة أو الاختبار)
└─────────┬─────────┘
          ▼
┌───────────────────┐     validateStart(start, telemetry)
│  SearchAlgorithm  │ ──▶ إذا كان الوضع غير قانوني: buildFailedResult(...)
│    .solve(...)    │
└─────────┬─────────┘
          ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         حلقة البحث (Search Loop)                        │
│   1. فحص سقف العقد: expandedNodes >= maxNodes ──▶ buildNodeCapResult()  │
│   2. تسجيل التوسيع: telemetry.recordExpansion(state, frontierSize, ...) │
│   3. توليد الأبناء: MovesEngine.getSuccessors(state, blackPolicy: ...)  │
│      (كل نقلة أبيض + رد أسود حتمي = SuccessorTransition واحد بتكلفة 1) │
│   4. تسجيل التوليد والذاكرة: recordGeneration() & updateMaxFrontier()   │
└─────────┬───────────────────────────────────────────────────────────────┘
          ▼ (عند الوصول إلى كش مات)
┌─────────────────────────────────────────────────────────────────────────┐
│      إعادة بناء المسار: reconstructPath() أو buildStepsFromTransitions() │
│   تحويل كل SuccessorTransition إلى لقطتي MoveStep (نقلة أبيض + رد أسود) │
│   مع حساب g/h/f ومربعات الهجوم ومخارج الهروب والوسوم التكتيكية          │
└─────────┬───────────────────────────────────────────────────────────────┘
          ▼
┌───────────────────┐
│   SearchResult    │  (status, path, SearchMetrics, downsampled trace)
└───────────────────┘
```

---

### ٣.٢ تفصيل الملفات الأساسية في `lib/ai_engine/`

#### ١) `search_models.dart` — نماذج البيانات وهياكل البحث
- **`BoardState` والترتيب القياسي (`_canonicalize` و`stateKey`)**:
  - عند إنشاء أي `BoardState`، تُرتَّب قائمة القطع تلقائياً عبر `_canonicalize(raw)` حسب `(type.index, row, col)` ثم يُبنى نص فريد `stateKey` ويُخزَّن `_cachedHashCode = Object.hash(boardSize, turn, stateKey)`.
  - **أهميتها في `KRRK`:** لو كان لديك رُخّان على `a1` و`f5` ثم تبادلا المواقع، بدون `_canonicalize` سيعتبرهما `Set<BoardState>` حالتين مختلفتين مما يضاعف شجرة البحث! الترتيب القياسي يجعلهما متطابقتين تماماً في `==` و`hashCode`.
- **`GridPos(row, col)`**:
  - `row = 0` هو الصف `6` (الأعلى) و`row = 5` هو الصف `1` (الأسفل)؛ `col = 0` هو العمود `a` و`col = 5` هو العمود `f`.
  - يوفّر `toAlgebraic()`، و`GridPos.fromAlgebraic()`، و`chebyshevDistanceTo(other)` (`max(|dr|, |dc|)` — عدد خطوات الملك)، و`manhattanDistanceTo(other)`.
- **`ChessMove`**: يصف نصف نقلة (`actor`, `piece`, `from`, `to`, `capturedPiece`) مع `toNotation(...)` لتنسيق التدوين الجبري مثل `Re6#` أو `Kxb5`.
- **`SuccessorTransition`**: يغلف حافة كاملة في شجرة البحث: `whiteMove` + `midState` (بعد الأبيض مباشرة) + `blackMove` (`null` عند المات) + `nextState` + `stepCost` (`1.0`) + وسوم `whiteTacticalTag`/`blackTacticalTag` + خاصية سريعة `bool get isCheckmate => whiteTacticalTag == TacticalTag.deliverCheckmate`.
- **`MinHeap<T>`**: رتل أولوية ثنائي (`add` و`removeFirst` بتعقيد `O(log n)`) مكتوب بـ Pure Dart دون حزم خارجية، تعتمد عليه `A*` و`Greedy`.

#### ٢) `moves_engine.dart` — قوانين الشطرنج 6×6 وتوليد النقلات
| الدالة داخل `MovesEngine` | ماذا تفعل ولماذا صُمّمت هكذا؟ |
| :--- | :--- |
| `getPieceAttackedSquares(state, piece, {bool ignoreBlackKing = false})` | تحسب المربعات المهددة من قطعة بيضاء واحدة. تضيف مربع أي قطعة بيضاء صديقة (لتسجيلها **محمية** ضد أكل الملك الأسود) ثم توقف الشعاع خلفها. عند `ignoreBlackKing: true` (وضع **X-ray**) يستمر شعاع الرُخ/الوزير/الفيل **عبر** الملك الأسود حتى لا يهرب الملك للخلف على نفس خط الكش! |
| `getAttackedSquares(state, {ignoreBlackKing})` | تجمع اتحاد المربعات المهددة من كل القطع البيضاء `state.whitePieces`. |
| `isCheck(state)` | تفحص إن كان موقع الملك الأسود موجوداً داخل `getAttackedSquares(state, ignoreBlackKing: false)`. |
| `isCheckmate(state)` | `isCheck(state) && getBlackKingMoves(state).isEmpty`. |
| `isStalemate(state)` | `!isCheck(state) && getBlackKingMoves(state).isEmpty`. |
| `hasSufficientMatingMaterial(state)` | تعيد `true` فقط إذا بقي للأبيض وزير أو رُخ أو فيلان على مربعين بلونين متعاكسين (`(row + col) % 2`). |
| `validatePosition(state)` | تفحص 9 حالات عدم قانونية (`OUT_OF_BOUNDS`, `OVERLAPPING_PIECES`, `MISSING/DUPLICATE_WHITE/BLACK_KING`, `ADJACENT_KINGS`, `BLACK_KING_IN_CHECK`, `INSUFFICIENT_MATERIAL`) وتعيد رسائل بالعربية والإنجليزية. |
| `getWhiteMoves(state)` | تولّد كل نقلات الأبيض القانونية؛ تمنع تلامس الملكين (`chebyshevDistanceTo(bk.pos) <= 1`) وتُوقف القطع المنزلقة عند أي قطعة تشغل مربعاً. |
| `getBlackKingMoves(state)` | تستخدم `getAttackedSquares(state, ignoreBlackKing: true)` لإيجاد كل مربعات الهروب الآمنة (أو أكل قطعة بيضاء غير محمية). |
| `chooseBlackKingMove(state, {policy})` | تختار رد الأسود الحتمي: **أولاً** تأكل أعلى قطعة بيضاء غير محمية (`WQ > WR > WB`)؛ وإلا في `centerSeeking` تختار أقرب مربع لمركز الرقعة `(2.5, 2.5)` بمسافة إقليدية مربعة، وفي `evasive` تُعظّم `(mobility * 3.0) - (centerDist * 2.5) + (edgeDist * 2.0) + (kingDist * 0.4)`. |
| `getSuccessors(state, {blackPolicy, pruneDeadEnds = true})` | تولّد كل `SuccessorTransition`: إذا حقّقت نقلة الأبيض `isCheckmate(midState)` تُضاف فوراً (`blackMove: null`)؛ وإلا تُقصّ حالات `isStalemate(midState)` وحالات فقدان مادة المات بعد أكل الأسود لقطعة غير محمية، وتُصنّف كل نقلة بـ `TacticalTag`. |

#### ٣) `heuristics.dart` — الدالة الاستدلالية المقبولة (`endgameHeuristic`)
- **`edgeDistance(GridPos pos, int boardSize)`**:
  $$\text{d\_edge} = \min(\text{row},\; (n-1)-\text{row},\; \text{col},\; (n-1)-\text{col})$$
- **`endgameHeuristic(BoardState state)`**:
  - تعيد `0.0` إذا كانت الحالة بالفعل `MovesEngine.isCheckmate(state)`.
  - إذا كان لدى الأبيض قطعة ثقيلة واحدة (`KRK` أو `KQK`):
    $$h(s) = \max\left(1,\; d_{\text{edge}} + 1,\; \left\lceil \frac{d_{\text{kings}} - 1}{2} \right\rceil\right)$$
    حيث `kingBound = dKings >= 3 ? ((dKings - 1) / 2).ceil() : 1`.
  - في النهايات متعددة القطع (`KRRK`, `KRBK`, `Custom`): يمكن نظرياً تنفيذ كش مات في الوسط خلال نقلة واحدة، لذا تعيد `1.0` كحد أدنى مقبول صارم.
- **برهان القبولية (Admissibility Proof — $h(s) \le h^*(s)$ دائماً):**
  1. أي حالة غير مات تحتاج على الأقل `1` نقلة أبيض (`>= 1`).
  2. في `KRK`/`KQK` يستحيل الكش مات إلا والملك الأسود على الحافة (`d_edge == 0`)؛ وحيث إن الملك الأسود يخطو مربعاً واحداً كل دور، فلا يمكن دفعه للحافة في أقل من `d_edge` أدوار + `1` دور لتوجيه المات = على الأقل `d_edge + 1` أدوار.
  3. كما يتطلب الكش مات بـ `KRK`/`KQK` مساعدة الملك الأبيض بحيث يكون `d_kings <= 2`؛ وفي كل دور كامل (أبيض + أسود) يمكن للملكين الاقتراب بحد أقصى مربعين (1 من الأبيض + 1 لو اقترب الأسود)، لذا يلزم على الأقل `⌈(d_kings - 1) / 2⌉` دوراً (مثلاً عند `d_kings = 3` يلزم `1` دور، وعند `d_kings = 5` يلزم `2` دورين).
  4. بما أن كل حدّ من الحدود الثلاثة هو حدّ أدنى حقيقي، فإن `max` بينها يظل **حداً أدنى مقبولاً لا يبالغ أبداً**، مما يضمن أمثلية `A*` و`IDA*`!

#### ٤) `base_algorithm.dart`, `algorithm_registry.dart`, `isolate_runner.dart`
- **`SearchTelemetry`** (`base_algorithm.dart`):
  - يقيس الزمن بـ `Stopwatch`، ويحسب `expandedNodes`، `generatedNodes`، و`maxFrontierSize` عبر `updateMaxFrontier(frontierSize)`.
  - يُخزّن عينات مسار البحث `trace` بحد أقصى `maxTraceSamples = 60` عبر **ضغط ديناميكي (Dynamic Downsampling)**: عند تجاوز 60 عينة يحذف العناصر الفردية ويضاعف `_traceStride *= 2`، فيبقى الأثر خفيفاً جداً ولا يبطّئ البحث.
- **`reconstructPath` & `buildStepsFromTransitions`** (`base_algorithm.dart`):
  - `reconstructPath` تتبع خريطة الآباء `cameFrom` للخلف من الهدف حتى البداية ثم تستدعي `buildStepsFromTransitions`.
  - `buildStepsFromTransitions` تفكّ كل `SuccessorTransition` إلى لقطة `MoveStep` لنقلة الأبيض ثم لقطة `MoveStep` لرد الأسود (إن لم يكن مات) مع حساب `g/h/f` ومربعات الهجوم ومنافذ الهروب.
- **`AlgorithmRegistry`** (`algorithm_registry.dart`):
  - السجل المركزي الوحيد (`registeredAlgorithms`) الذي يضم الخوارزميات السبع بالترتيب الأكاديمي: `BfsAlgorithm`, `DfsAlgorithm`, `IdsAlgorithm`, `GreedyAlgorithm`, `AStarAlgorithm`, `IdaStarAlgorithm`, `HillClimbingAlgorithm`.
  - كل شاشات الواجهة والمقارنة تقرأ من `AlgorithmRegistry.all` و`activeCategories` ديناميكياً.
- **`AiEngineRunner`** (`isolate_runner.dart`):
  - يوفّر `solveInBackground(...)` و`benchmarkAllInBackground(...)` عبر `Isolate.run(...)` (مع بديل `Future.microtask` على الويب عبر `_isWeb = identical(0, 0.0)`)، مما يُبقي واجهة Flutter تعمل بسلاسة 60fps أثناء تشغيل كل الخوارزميات السبع دون تجميد الشاشة.

---

### ٣.٣ تفصيل الخوارزميات السبع (`lib/ai_engine/algorithms/*.dart`)

#### ١. `bfs_algorithm.dart` — `BfsAlgorithm` (Uninformed)
- **بنية البيانات والحلقة:** طابور `Queue<(BoardState, int)>` (FIFO) مع `visited = <BoardState>{start}` وخريطة `cameFrom` لإعادة بناء المسار.
- **منع الدورات والتوقف:** تمنع `visited.add(next)` زيارة أي حالة مرتين؛ وتتوقف نظيفاً بـ `buildNodeCapResult` عند `expandedNodes >= maxNodes` وتتجاهل التوسيع عند `depth >= maxDepth`.
- **توقيت فحص الهدف ولماذا:** تفحص الهدف **عند التوليد (Early Goal Check)** بمجرد ظهور `MovesEngine.isCheckmate(next)` داخل حلقة الأبناء (وكذلك عند السحب للأمان). هذا آمن ويحافظ على الأمثلية 100% لأن `BFS` تزور المستويات بترتيب تصاعدي وكل خطوة تكلفتها موحّدة `1.0`.
- **قياس الذاكرة (`maxFrontierSize`):** تُمرّر `frontierSize: queue.length` في كل `recordExpansion`؛ فتعكس بدقة النمو الأُسّي `O(b^d)` لطابور المستويات.
- **القوة والضعف في Benchmark:** مرجع الأمثلية والاكتمال (أقصر مسار مضمون دائماً)، لكنها تفتح أكبر عدد من العقد وتستهلك أعلى ذاكرة على المواضع العميقة.

#### ٢. `dfs_algorithm.dart` — `DfsAlgorithm` (Uninformed)
- **بنية البيانات والحلقة:** مكدس LIFO من نوع `List<(BoardState, int)>` مع دفع الأبناء بترتيب عكسي (`i = successors.length - 1` نزولاً إلى `0`) حتى يُسحب أول ابن مولّد أولاً.
- **منع الدورات والتوقف:** تستخدم `visited = <BoardState>{start}` وتفرض حد عمق آمن `final depthCap = maxDepth > 16 ? 16 : maxDepth` لمنع التيه في مسارات شطرنج طويلة غير مفيدة، إضافةً إلى `maxNodes`.
- **توقيت فحص الهدف ولماذا:** تفحص `MovesEngine.isCheckmate(next)` مبكراً عند التوليد لتتوقف فور إيجاد **أي** كش مات (وليس أقصره).
- **قياس الذاكرة (`maxFrontierSize`):** تُمرّر `frontierSize: stack.length`، وهو أصغر بكثير من طابور `BFS` (`O(b · m)`).
- **القوة والضعف في Benchmark:** سريعة أحياناً وبذاكرة صغيرة، لكنها غير مثلى (قد تُرجع حلاً من 12–16 نقلة لمسألة مات في 2) وغير مكتملة إذا وقع الحل أعمق من `depthCap` أو حُجب بسبب `visited` العالمية.

#### ٣. `ids_algorithm.dart` — `IdsAlgorithm` (Uninformed)
- **بنية البيانات والحلقة:** حلقة خارجية `for (var limit = 1; limit <= maxDepth; limit++)` تستدعي دالة عودية `_depthLimitedSearch` تستخدم مجموعة مسار حالي `onPath = <BoardState>{start}` ومكدس انتقالات `pathTransitions = <SuccessorTransition>[]`.
- **منع الدورات والتوقف:** تمنع `onPath` الدورات على **الفرع النشط فقط** (تُضاف الحالة قبل النداء العودي وتُزال بعد التراجع `onPath.remove(next)`). تُرجع `_DlsOutcome` (`found`, `cutoff`, `exhausted`, `nodeCap`)؛ فإذا عادت `exhausted` (لم يحدث أي قصّ عمق) تتوقف فوراً وتعيد `buildFailedResult` بدلاً من إكمال التكرار حتى `maxDepth`.
- **توقيت فحص الهدف ولماذا:** تفحص `transition.isCheckmate` مبكراً عندما `depth < limit` ولا تتعمّق داخل العقد غير المات عند `depth + 1 >= limit` (تسجّل `anyCutoff = true` فقط). هذا يحفظ الأمثلية 100% لأن كل الحدود الأصغر `1..limit-1` فُحصت سابقاً دون حل، كما يوفّر عشرات أضعاف التوسيعات!
- **قياس الذاكرة (`maxFrontierSize`):** تستدعي `telemetry.updateMaxFrontier(pathTransitions.length + 1)`، فيسجل Benchmark ذاكرة خطية صغيرة جداً (مثلاً `3` لمات في نقلتين) مقابل مئات العقد في `BFS`.
- **القوة والضعف في Benchmark:** تجمع بين **أمثلية واكتمال `BFS`** و**ذاكرة `DFS` الخطية `O(b · d)`**، لكنها تعيد توليد المستويات العليا فتصبح أبطأ وتفتح عقداً أكثر على المواضع العميقة غير الموجّهة.

#### ٤. `greedy_algorithm.dart` — `GreedyAlgorithm` (Informed)
- **بنية البيانات والحلقة:** رتل أولوية `MinHeap<_GreedyNode>` مرتّب **حصرياً حسب `h(n)`** (`a.h.compareTo(b.h)`) مع كسر التعادل بـ `order` (ترتيب الإدخال) لضمان الحتمية.
- **منع الدورات والتوقف:** تحتفظ بـ `visited = <BoardState>{start}` و`cameFrom` لمنع الحلقات اللانهائية، وتحترم `maxNodes` و`maxDepth` (`if (currentNode.g >= maxDepth) continue`).
- **توقيت فحص الهدف ولماذا:** تفحص الهدف مبكراً عند التوليد (`if (edge.isCheckmate || MovesEngine.isCheckmate(next))`) وكذلك عند السحب، لأنها أصلاً لا تضمن الأمثلية وتستهدف أسرع وصول ممكن للمات.
- **قياس الذاكرة (`maxFrontierSize`):** تسجل `frontierSize: openHeap.length`، وتسجّل `f: currentNode.h` في الـ trace لأن معادلتها `f(n) = h(n)`.
- **القوة والضعف في Benchmark:** غالباً الأسرع أو من الأقل توسيعاً للعقد بفضل اندفاعها المباشر نحو أقل `h(n)`، لكنها قد تتخذ مساراً غير أمثل (أطول من `BFS`/`A*`) لأنها تتجاهل التكلفة المتراكمة `g(n)`.

#### ٥. `astar_algorithm.dart` — `AStarAlgorithm` (Informed)
- **بنية البيانات والحلقة:** رتل أولوية `MinHeap<_AStarNode>` مرتّب حسب `f(n) = g(n) + h(n)`، مع كسر التعادل بأصغر `h(n)` (الأقرب للمات) ثم `order`، وخريطة `bestG = <BoardState, double>{start: 0.0}` و`cameFrom`.
- **منع الدورات والتوقف:** تتجاهل النسخ القديمة في الـ Heap عبر `if (currentNode.g > (bestG[current] ?? double.infinity)) continue;` وتحدّث الأب فقط عند إيجاد مسار أرخص (`newG < bestG[next]`)، مع احترام `maxNodes` و`maxDepth`.
- **توقيت فحص الهدف ولماذا:** تفحص الهدف **عند السحب من الـ Heap (`removeFirst`) وليس عند التوليد**! لأن حالة الهدف قد تُولَّد لأول مرة عبر مسار غير أمثل بتكلفة `g` أكبر؛ أما عند سحبها بأقل `f` من قمة الـ Heap ومع `h` مقبولة (`h(goal) = 0`), فيُضمن رياضياً عدم وجود أي مسار أرخص منها!
- **قياس الذاكرة (`maxFrontierSize`):** تسجل `frontierSize: openHeap.length` (تعقيد أسّي `O(b^d)` لكنه عملياً أصغر بكثير من `BFS` بفضل التوجيه).
- **القوة والضعف في Benchmark:** نجمة الأداء المتوازن — تضمن **أقصر مسار أمثل** مع تقليص ضخم في العقد المفتوحة مقارنةً بـ `BFS`، وعيبها الوحيد هو الاحتفاظ بكل العقد في الـ Heap (`O(b^d)` ذاكرة).

#### ٦. `ida_star_algorithm.dart` — `IdaStarAlgorithm` (Memory-Bounded)
- **بنية البيانات والحلقة:** تبدأ بعتبة `threshold = endgameHeuristic(start)` وتُشغّل بحثاً عمقياً عودياً `_search` يقصّ كل فرع يتجاوز `f = g + h > threshold`، مع `onPath` ومكدس `pathTransitions` وترتيب خفيف للأبناء حسب `nextH` (ثم `index`) لاستكشاف الفروع الواعدة أولاً.
- **منع الدورات والتوقف:** تستخدم `onPath` على الفرع النشط فقط. تتوقف عند `found`، أو `nodeCap` (`expandedNodes >= maxNodes`)، أو إذا عادت `nextThreshold == double.infinity` (استنفاد الفضاء)، أو عند `threshold > maxDepth`.
- **توقيت فحص الهدف ولماذا:** عند وجود `transition.isCheckmate` تفحص شرط العتبة `if (nextG <= threshold)`: إذا تحقق تُرجع `found` فوراً (ويكون أمثل حتماً لأن كل العتبات الصحيحة الأصغر لم تحتوِ حلاً)؛ وإلا لا تقبله بعد وتحدّث `nextThreshold = math.min(nextThreshold, nextG)` ليُفحص في الدورة القادمة!
- **قياس الذاكرة (`maxFrontierSize`):** تسجل `pathTransitions.length + 1`، فتحقق نفس أمثلية `A*` بذاكرة خطية `O(b · d)` (بضع عقد فقط بدل مئات العقد في `A*` و`BFS`).
- **القوة والضعف في Benchmark:** الحل الأكاديمي الأمثل لعيب الذاكرة في `A*` (كاملة ومثلى بذاكرة خطية)، ومقايضتها أنها قد تعيد توسيع بعض العقد بين دورات العتبات المتتالية.

#### ٧. `hill_climbing_algorithm.dart` — `HillClimbingAlgorithm` (Local Search)
- **بنية البيانات والحلقة:** Steepest-Ascent Hill Climbing ببذرة حتمية `math.Random(7)` لإمكانية تكرار نفس النتائج في العرض والاختبار؛ تنفّذ حتى `_maxRestarts = 8` محاولات، وبحد أقصى `maxDepth` خطوة في كل محاولة.
- **منع الدورات والتوقف:** تحتفظ بـ `visited` خاصة بكل محاولة لمنع التذبذب ذهاباً وإياباً (2-cycles). إذا خلت الجيران غير المُزارة أو كان أفضل جار أسوأ من الحالي (`minH > currentH` — قمة/قاع محلي)، تنهي المحاولة وتبدأ التالية؛ وإذا فشلت المحاولات الثماني تعيد `buildFailedResult(..., errorCode: 'LOCAL_MINIMUM')`.
- **توقيت فحص الهدف ولماذا:** تفحص كل الجيران أولاً، وإذا وُجد أي `transition.isCheckmate` تضيفه وتُنهي البحث فوراً (`buildSolvedResult`). وإلا تجمع كل الجيران المتعادلين عند `minH <= currentH` (تسمح بحركات الهضبة Sideways/Plateau Moves) وتختار عشوائياً بينهم بـ `rng.nextInt(bestNeighbors.length)`.
- **قياس الذاكرة (`maxFrontierSize`):** تستدعي `telemetry.updateMaxFrontier(1)` وتمرّر `frontierSize: 1` دائماً ليعكس بدقة الذاكرة الثابتة `O(1)`.
- **القوة والضعف في Benchmark:** أقل استهلاك ذاكرة ممكن في المطلق (`Frontier = 1`) وسريعة جداً حين تصيب، لكنها غير مكتملة وغير مثلى وقد تتعثر عند هضاب دالة التقدير أو القمم المحلية.

---

### ٣.٤ أمثلة عملية بالأرقام من محركنا 6×6 (Concrete Worked Examples)

#### مثال ١: تتبّع `MovesEngine.getSuccessors` خطوة بخطوة
- **الوضع الابتدائي** (`MovesEngine.presetPosition(EndgameMode.krk, variant: 1)` — مات في ٢):
  - `WK = c3 (3, 2)`، `WR = e5 (1, 4)`، `BK = a6 (0, 0)`، مركز الرقعة `(2.5, 2.5)`.
- لنختبر **٣ نقلات مرشحة للأبيض** داخل `getSuccessors(state, blackPolicy: BlackPolicy.centerSeeking)`:
  1. **نقلة طبيعية مقبولة (`WK c3 → b4` أي `(3,2) → (2,1)`):**
     - `midState`: `WK (2,1)`, `WR (1,4)`, `BK (0,0)` — ليس كشاً.
     - `getBlackKingMoves(midState)`: المربعات المجاورة لـ `(0,0)` هي `(1,0)` و`(1,1)` (كلاهما مهدد بالرُخ والملك) والمربع `(0,1) b6` (آمن!).
     - `chooseBlackKingMove` تختار الرد الوحيد `BK a6 → b6`.
     - يُنتَج `SuccessorTransition` بتكلفة `1.0` ووسم `advanceKing` للأبيض و`centralize` للأسود (`nextState: WK b4, WR e5, BK b6`).
     - **وفي النقلة التالية من `nextState`:** عند لعب `WR e5 → e6` (`(1,4) → (0,4)`):
       - `isCheck(midState) == true` (الرُخ يكش على الصف `0`).
       - `getBlackKingMoves` بوضع `ignoreBlackKing: true` (X-ray) تمنع `(0,0)` و`(0,2)`، و`WK (2,1)` يغطي `(1,0), (1,1), (1,2)` ← صفر مخارج!
       - يتحقق `isCheckmate(midState) == true` فيُنتَج `SuccessorTransition` بـ `blackMove: null` و`whiteTacticalTag: deliverCheckmate` (`transition.isCheckmate == true`).
  2. **نقلة تُقصّ تلقائياً — خطأ فادح (`WR e5 → b5` أي `(1,4) → (1,1)`):**
     - الرُخ على `(1,1)` غير محمي لأن `chebyshevDistance(WK(3,2), (1,1)) = 2 > 1`.
     - `chooseBlackKingMove` تطبّق الأولوية الأولى (أكل القطع غير المحمية) فيلعب الأسود `Kxb5`.
     - في `nextState` لم يتبقَّ غير الملكين ← `hasSufficientMatingMaterial(nextState) == false` ← **تُقصّ هذه الحافة فوراً** لأن `pruneDeadEnds: true`!
  3. **نقلة تُقصّ تلقائياً — تعادل Stalemate:**
     - افترض الوضع `WK c4 (2,2)`, `BK a6 (0,0)` ولعب الأبيض `WR → b5 (1,1)` (محمي بالملك الأبيض):
     - الملك الأسود على `(0,0)` **ليس في كش**، لكن `(0,1)` و`(1,0)` مهددان بالرُخ و`(1,1)` محمي بالملك الأبيض ← `isStalemate(midState) == true` ← **تُقصّ فوراً** فلا يضيّع البحث أي عقدة فيها.

#### مثال ٢: حساب `endgameHeuristic(state)` يدوياً وإثبات القبولية
نستخدم معادلة `heuristics.dart`:
$$h(s) = \max\left(1,\; d_{\text{edge}} + 1,\; \left\lceil \frac{d_{\text{kings}} - 1}{2} \right\rceil\right)$$

| الوضع المختبر | `d_edge` للملك الأسود | `d_kings` (Chebyshev) | `kingBound` | قيمة `endgameHeuristic` | التكلفة المثلى الحقيقية $h^*(s)$ | هل $h(s) \le h^*(s)$؟ |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| **١) وضع مفتوح (`KRK variant 3`)**<br>`WK a1 (5,0)`, `WR b1 (5,1)`, `BK d4 (2,3)` | `min(2, 3, 3, 2) = 2`<br>← `d_edge + 1 = 3` | `max(\|5-2\|, \|0-3\|) = 3` | `ceil((3-1)/2) = 1` | `max(1, 3, 1) = 3.0` | `≥ 5` نقلات | **نعم (مقبولة ✓)** |
| **٢) وضع مات في نقلة واحدة (`ai_engine_test`)**<br>`WK a4 (2,0)`, `WR f5 (1,5)`, `BK a6 (0,0)` | `min(0, 5, 0, 5) = 0`<br>← `d_edge + 1 = 1` | `max(\|2-0\|, \|0-0\|) = 2` | `1` (لأن `dKings < 3`) | `max(1, 1, 1) = 1.0` | `1` نقلة (`Rf6#`) | **نعم (دقيقة 100% ✓)** |
| **٣) بعد `Rf6#` (كش مات)**<br>`WK a4 (2,0)`, `WR f6 (0,5)`, `BK a6 (0,0)` | `isCheckmate == true` | — | — | `0.0` | `0` نقلات | **نعم (`h(goal) = 0` ✓)** |

#### مثال ٣: كيف تتصرف الخوارزميات السبع على نفس الوضع (مات في ٢: `WK c3, WR e5, BK a6`)
في هذا الوضع الابتدائي: `h(start) = 1.0` والحل الأمثل هو `2` نقلة بيضاء (`1. Kb4 Kb6 2. Re6#`):

| الخوارزمية | ماذا تضع في الـ Frontier وكيف تتحرك؟ | النتيجة المتوقعة |
| :--- | :--- | :--- |
| **BFS** | توسّع الجذر (عمق 0) وتضع **كل** حالات العمق 1 في الـ `Queue`، ثم توسّع العمق 1 بالترتيب حتى يصادف أول ابن يحقق `isCheckmate` في عمق 2. | حل أمثل (`2` نقلة) مع أعلى ذروة Frontier. |
| **DFS** | تدفع أبناء الجذر في `List` وتغوص في أول فرع حتى عمق `16` مع `visited` عالمية، فتتجول طويلاً قبل الوصول لمات. | حل قانوني لكنه غالباً أطول من `2` (غير أمثل). |
| **IDS** | دورة `limit = 1`: تفحص أبناء الجذر (لا يوجد مات في 1) وتعود `cutoff`. دورة `limit = 2`: تفحص عمق 1 وتجد المات في عمق 2 فوراً. | حل أمثل (`2` نقلة) وذروة Frontier خطية = `3` فقط! |
| **Greedy** | ترتب الحالات في `MinHeap` بـ `h(n)` فقط؛ كثير من الحالات عند الحافة لها `h = 1.0` فتتبع أولها حتى تصيب المات. | سريعة وبعقد قليلة، لكن قد تتجاوز `2` نقلة على أوضاع أعمق. |
| **A\*** | توسّع الجذر (`f = 0+1 = 1`)؛ حالات العمق 1 ذات `h = 1` تأخذ `f = 2` وحالات ابتعاد الأسود عن الحافة تأخذ `f = 3` (تُؤجَّل!)؛ يُسحب المات عند `f = 2+0 = 2`. | حل أمثل (`2` نقلة) بعقد أقل أو مساوية لـ `BFS`. |
| **IDA\*** | دورة 1 (`threshold = 1.0`): تُقصّ كل حالات العمق 1 لأن `f >= 2.0` ← `nextThreshold = 2.0`. دورة 2 (`threshold = 2.0`): توسّع فقط حالات `f = 2` (تقصّ حالات `f = 3`) وتجد المات عند `nextG = 2.0 <= 2.0`. | حل أمثل (`2` نقلة) مع تقليم `f` وذروة Frontier = `3`! |
| **Hill Climbing** | لا تخزّن أي طابور (`Frontier = 1`)؛ تختار عشوائياً (`Random(7)`) من جيران `h = 1.0` (حركة هضبة) حتى ترى جار المات الفوري أو تعيد المحاولة. | ذاكرة `O(1)` (`Frontier = 1`)؛ تحل مات-في-٢، وقد تتعثر في قمة محلية على أوضاع أعمق. |

---

## القسم ٤: بنك أسئلة المناقشة — من منظور المعيد/الدكتورة (20 TA Viva Q&A)

### المجموعة أ: أسئلة مفاهيم الـ AI وصياغة المشكلة (7 أسئلة)

1. **السؤال:** لماذا صُنّف الوكيل كـ Goal-Based Agent وليس Simple Reflex أو Utility-Based Agent؟
   - **الإجابة النموذجية الواثقة:** الـ Simple Reflex يتصرف بردّ فعل فوري بلا تخطيط للمستقبل فيفشل في الكش مات المتعدد النقلات. والـ Utility-Based يوازن بين درجات منفعة متضاربة (مثل مكسب مقابل مخاطرة). أما وكيلنا فيبني شجرة بحث باستخدام نموذج الانتقال لإيجاد مسار يحقق **هدفاً ثنائياً واضحاً** هو الكش مات (`isCheckmate == true`) بأقل عدد من النقلات، وهذا التعريف الدقيق للـ Goal-Based Problem-Solving Agent.
   - **الدليل من الكود:** `lib/ai_engine/base_algorithm.dart -> SearchAlgorithm.solve()` و`lib/ai_engine/moves_engine.dart -> MovesEngine.isCheckmate()`.

2. **السؤال:** الشطرنج لعبة بين لاعبين (Multi-Agent Adversarial) — كيف تصف البيئة بأنها Single-Agent وDeterministic؟
   - **الإجابة النموذجية الواثقة:** لأن الملك الأسود في مشروعنا ليس خصماً مستقلاً يبحث بـ Minimax/Alpha-Beta، بل يتبع **سياسة حتمية ثابتة ومعلومة** (`centerSeeking` أو `evasive`) مدمجة مباشرةً داخل نموذج الانتقال. أي أن كل فعل من الأبيض ينتج حالة تالية وحيدة ومحددة مسبقاً، فتحولت المسألة رياضياً إلى بحث أحادي الوكيل في بيئة حتمية.
   - **الدليل من الكود:** `lib/ai_engine/moves_engine.dart -> MovesEngine.chooseBlackKingMove()` و`MovesEngine.getSuccessors()`.

3. **السؤال:** لماذا لم تنفذوا Uniform-Cost Search (UCS) أو Bidirectional Search؟
   - **الإجابة النموذجية الواثقة:** أولاً: تكلفة كل نقلة لدينا موحّدة (`stepCost = 1.0`)، وعند تساوي التكاليف يتطابق سلوك `UCS` رياضياً مع `BFS` تماماً (فيُغني `BFS` و`IDS` عنه دون تكرار). ثانياً: الـ Bidirectional Search يحتاج معرفة **حالة هدف واحدة** للبدء منها للخلف، بينما في الشطرنج توجد عشرات أو مئات من تشكيلات الكش مات الممكنة، فضلاً عن صعوبة عكس دالة رد الأسود الحتمية `chooseBlackKingMove`.
   - **الدليل من الكود:** `lib/ai_engine/search_models.dart -> SuccessorTransition.stepCost = 1.0` و`lib/ai_engine/algorithms/bfs_algorithm.dart`.

4. **السؤال:** ما الذي يضمن أن `endgameHeuristic` مقبولة (Admissible)؟ وماذا يحدث لـ `A*` و`IDA*` لو بالغت في التقدير؟
   - **الإجابة النموذجية الواثقة:** هي مقبولة لأنها تحسب **حداً أدنى فيزيائياً مستحيل كسره**: على الأقل `1` نقلة لغير المات، وعلى الأقل `d_edge + 1` لدفع الملك الأسود للحافة ثم إماتته، وعلى الأقل `⌈(d_kings - 1)/2⌉` لتقريب الملكين حتى مسافة `<= 2` (مع حد `1.0` للنهايات متعددة القطع و`0.0` عند المات). لو بالغت الدالة (`h(n) > h*(n)`) فقد تقصّ `IDA*` المسار الأمثل وتؤخر `A*` سحبه من الـ Heap، فتفقد الخوارزميتان **ضمان الأمثلية (Optimality)**.
   - **الدليل من الكود:** `lib/ai_engine/heuristics.dart -> endgameHeuristic()` و`edgeDistance()`.

5. **السؤال:** لماذا أعادت `Greedy` أو `DFS` مساراً أطول من `BFS` على نفس الرقعة؟
   - **الإجابة النموذجية الواثقة:** `DFS` تغوص عميقاً في أول فرع دون مقارنة طول المسارات، و`Greedy` تعتمد على `f(n) = h(n)` وتتجاهل التكلفة الفعلية `g(n)` فتنجذب لأي حركة تقلل `h` أو تبقيه صغيراً حتى لو كانت تدور في مسار أطول. وحدهما الخوارزميات التي تراعي `g(n)` (مثل `BFS`, `IDS`, `A*`, `IDA*`) تضمن أقصر حل.
   - **الدليل من الكود:** `lib/ai_engine/algorithms/greedy_algorithm.dart -> openHeap comparator` و`lib/ai_engine/algorithms/dfs_algorithm.dart -> stack`.

6. **السؤال:** ما العلاقة الدقيقة بين الزوجين `BFS → IDS` و`A* → IDA*`؟
   - **الإجابة النموذجية الواثقة:** كلا الانتقالين يطبقان **نفس الفكرة الهندسية**: استبدال التخزين الأسّي للـ Frontier (`O(b^d)`) بتكرار البحث العمقي ذي الذاكرة الخطية (`O(b · d)`) مع الحفاظ على الاكتمال والأمثلية! الفرق أن `IDS` تزيد حد **العمق `l`** (Uninformed مثل `BFS`)، بينما `IDA*` تزيد حد **تكلفة `f = g + h`** (Informed مثل `A*`).
   - **الدليل من الكود:** `lib/ai_engine/algorithms/ids_algorithm.dart -> for (var limit = 1; ...)` مقابل `lib/ai_engine/algorithms/ida_star_algorithm.dart -> while (threshold <= maxDepth ...)`.

7. **السؤال:** لماذا تفشل `Hill Climbing` في بعض الأوضاع رغم وجود 8 محاولات إعادة تشغيل؟
   - **الإجابة النموذجية الواثقة:** لأن دالة `endgameHeuristic` تنتج قيماً صحيحة صغيرة (`1, 2, 3`) مما يخلق **هضاباً واسعة (Plateaus)** تتساوى فيها عشرات النقلات في نفس `h`؛ وبما أن `Hill Climbing` لا تحتفظ بـ Frontier ولا تتراجع للخلف (No Backtracking)، قد تنحصر المحاولة في قاع محلي (`minH > currentH`) أو تستهلك `maxDepth` على هضبة دون إيجاد المات. هذا يثبت عملياً في الـ Benchmark أن البحث المحلي غير مكتمل.
   - **الدليل من الكود:** `lib/ai_engine/algorithms/hill_climbing_algorithm.dart -> if (bestNeighbors.isEmpty || minH > currentH) break;`.

---

### المجموعة ب: أسئلة "افتح الكود واشرحلي السطر ده" في `lib/ai_engine/` (9 أسئلة)

8. **السؤال:** افتح `search_models.dart`: لماذا ترتّب القطع قياسياً داخل `BoardState`؟ وما الخطأ الذي يحدث في `KRRK` بدون ذلك؟
   - **الإجابة النموذجية الواثقة:** الدالة `_canonicalize` ترتّب القطع حسب `(type.index, row, col)` قبل بناء `stateKey` و`_cachedHashCode`. في نهاية رُخّين (`KRRK`) لو كان الرُخ ١ في `a1` والرُخ ٢ في `f4` ثم تبادلا مواقعهما، ستكون الرقعة متطابقة تماماً؛ وبدون الترتيب القياسي سيعتبرها `visited` حالتين مختلفتين مما يسبّب تضخماً مضاعفاً في فضاء البحث!
   - **الدليل من الكود:** `lib/ai_engine/search_models.dart -> BoardState._canonicalize()` و`BoardState.stateKey`.

9. **السؤال:** افتح `moves_engine.dart`: لماذا يوجد المعامل `ignoreBlackKing: true` (وضع X-ray) في `getPieceAttackedSquares`؟ أعطِ مثالاً للخطأ الذي يمنعه.
   - **الإجابة النموذجية الواثقة:** افترض أن الملك الأسود في `b6` والرُخ الأبيض يكشّه من `e6`. لو أوقفنا شعاع الرُخ عند الملك الأسود (`ignoreBlackKing: false`) فسيظن المحرك أن المربع `a6` خلف الملك آمن، فيسمح للملك الأسود بالهروب للخلف على نفس خط الكش وهي نقلة **غير قانونية**! تفعيل `ignoreBlackKing: true` داخل `getBlackKingMoves` يمرّر الشعاع عبر الملك الأسود ليمنع هذا التراجع غير القانوني.
   - **الدليل من الكود:** `lib/ai_engine/moves_engine.dart -> MovesEngine.getPieceAttackedSquares()` (السطر `if (!ignoreBlackKing) break;`) و`MovesEngine.getBlackKingMoves()`.

10. **السؤال:** افتح `moves_engine.dart`: لماذا تدمج `getSuccessors` نقلة الأبيض وردّ الأسود في `SuccessorTransition` واحد وتقصّ الـ Stalemate وفقدان المادة؟
    - **الإجابة النموذجية الواثقة:** لأن رد الأسود حتميّ بالكامل، فدمجه مع نقلة الأبيض يجعل كل حافة في شجرة البحث تمثّل دوراً كاملاً (`stepCost = 1.0`) وتظل كل العقد في الشجرة على دور الأبيض. أما قصّ `isStalemate(midState)` و`!hasSufficientMatingMaterial(nextState)` (عند `pruneDeadEnds: true`) فيمنع الخوارزميات من إضاعة الوقت في استكشاف حالات تعادل مستحيل الفوز منها.
    - **الدليل من الكود:** `lib/ai_engine/moves_engine.dart -> MovesEngine.getSuccessors()`.

11. **السؤال:** افتح `astar_algorithm.dart`: لماذا تفحص الهدف عند **السحب** من `MinHeap` لا عند الإضافة؟ ولماذا نحتاج خريطة `bestG`؟
    - **الإجابة النموذجية الواثقة:** أول مسار يولّد حالة الهدف في `A*` قد لا يكون الأقصر (مثلاً `g = 4, f = 4` بينما يوجد فرع آخر لم يُوسَّع بعد بـ `f = 3` سيصل لنفس الهدف بـ `g = 3`). اختبار الهدف عند `openHeap.removeFirst()` يضمن أنه صاحب أقل `f` في الـ Frontier كلها، فيكون أمثل حتماً. وخريطة `bestG` تحل مشكلة عدم دعم `decreaseKey` في الـ Heap بتجاهل النسخ القديمة المكررة (`if (currentNode.g > bestG[current]) continue;`).
    - **الدليل من الكود:** `lib/ai_engine/algorithms/astar_algorithm.dart -> AStarAlgorithm.solve()`.

12. **السؤال:** قارن بين `bfs_algorithm.dart` و`dfs_algorithm.dart`: كيف تعمل `visited` في كل منهما ولماذا تتوقف `BFS` فوراً عند توليد كش مات؟
    - **الإجابة النموذجية الواثقة:** كلاهما يضيف الحالة إلى `visited` فور توليدها لمنع تكرار إدراجها في الـ `Queue` أو `Stack`. الفرق الجوهري أن `BFS` تزور المستويات بترتيب تصاعدي (`depth = 0, 1, 2...`)، لذا أول مرة تُولَّد فيها حالة تحقق `isCheckmate` عند عمق `depth + 1` يستحيل وجود حل أعمق أقل منها، فيكون التوقف المبكر آمناً وأمثل. أما `DFS` فتتوقف مبكراً أيضاً لكنها تقبل أول حل تصادفه أياً كان عمقه، و`visited` العالمية فيها قد تحجب مساراً أقصر لاحقاً.
    - **الدليل من الكود:** `lib/ai_engine/algorithms/bfs_algorithm.dart -> solve()` و`lib/ai_engine/algorithms/dfs_algorithm.dart -> solve()`.

13. **السؤال:** افتح `ids_algorithm.dart` و`ida_star_algorithm.dart`: لماذا تستخدم الخوارزميتان مجموعة `onPath` محلية للفرع بدلاً من `visited` عالمية؟
    - **الإجابة النموذجية الواثقة:** لسببين حاسمين: أولاً لو استخدمنا `visited` عالمية فستستهلك ذاكرة أسّية `O(b^d)` وتُفقد `IDS` و`IDA*` ميزتهما الأساسية وهي الذاكرة الخطية `O(b · d)`! ثانياً قد يصل البحث العمقي لحالةٍ أولاً عبر مسار طويل ثم يحتاج زيارتها لاحقاً عبر مسار أقصر؛ مجموعة `onPath` (تُضاف عند النزول وتُحذف عند التراجع `onPath.remove(next)`) تمنع الدورات داخل نفس الفرع دون حجب المسارات الأقصر.
    - **الدليل من الكود:** `lib/ai_engine/algorithms/ids_algorithm.dart -> _depthLimitedSearch()` و`lib/ai_engine/algorithms/ida_star_algorithm.dart -> _search()`.

14. **السؤال:** افتح `ida_star_algorithm.dart`: كيف تُحسب العتبة الجديدة `threshold` عند قصّ الفروع؟
    - **الإجابة النموذجية الواثقة:** كلما تجاوز فرع العتبة الحالية (`nextF > threshold` أو كش مات بـ `nextG > threshold`) لا نوسّعه بل نحدّث `nextThreshold = math.min(nextThreshold, nextF)`. وبذلك تُرجع كل دورة **أصغر قيمة `f` تجاوزت العتبة** في الشجرة كلها لتصبح هي عتبة الدورة التالية، مما يضمن عدم القفز فوق أي حل أمثل أبداً.
    - **الدليل من الكود:** `lib/ai_engine/algorithms/ida_star_algorithm.dart -> IdaStarAlgorithm._search()` و`solve()`.

15. **السؤال:** افتح `hill_climbing_algorithm.dart`: لماذا تسمح بحركات الهضبة (`minH <= currentH`) وتستخدم بذرة ثابتة `Random(7)`؟
    - **الإجابة النموذجية الواثقة:** لأن `endgameHeuristic` تعطي قيماً صحيحة قليلة (`1.0, 2.0, 3.0`)، ففي كثير من المواضع (مثل وضع مات-في-٢ حيث `h = 1.0`) لا يوجد جار يحسّن `h` صراحةً (`minH < currentH`)، بل يجب التحرك جانبياً على الهضبة (`minH == currentH`) لتضييق الخناق قبل ضربة المات! كما أن `math.Random(7)` تجعل كسر التعادل حتمياً وقابلاً للتكرار في العروض والاختبارات (Reproducible) بدلاً من نتائج متقلبة كل مرة.
    - **الدليل من الكود:** `lib/ai_engine/algorithms/hill_climbing_algorithm.dart -> HillClimbingAlgorithm.solve()`.

16. **السؤال:** افتح `base_algorithm.dart`: كيف تقيس استهلاك الذاكرة (`maxFrontierSize`) وكيف تبقي الـ `trace` خفيفاً دون إبطاء وقت التنفيذ؟
    - **الإجابة النموذجية الواثقة:** كل خوارزمية تمرّر حجم بنيتها النشطة (`queue.length`، `stack.length`، `openHeap.length`، `pathTransitions.length + 1`، أو `1`) إلى `SearchTelemetry.recordExpansion` / `updateMaxFrontier` لحفظ القيمة القصوى `maxFrontierSize`. ولحماية الأداء، يحدّ `SearchTelemetry` عينات `trace` عند `maxTraceSamples = 60` ويطبّق ضغطاً تلقائياً (`_traceStride *= 2` مع أخذ عنصر وترك عنصر) كلما امتلأت القائمة.
    - **الدليل من الكود:** `lib/ai_engine/base_algorithm.dart -> SearchTelemetry.updateMaxFrontier()` و`SearchTelemetry.recordExpansion()`.

---

### المجموعة ج: أسئلة المعمارية والتوسيع (4 أسئلة)

17. **السؤال:** لو طلب منك المعيد الآن أثناء المناقشة إضافة خوارزمية جديدة (مثل `UCS` أو `RBFS`)، ما الملفات التي ستلمسها بالضبط؟
    - **الإجابة النموذجية الواثقة:** ملفّين أساسيين فقط (وصفر تعديلات في أي شاشة UI!):
      1. إنشاء ملف جديد في `lib/ai_engine/algorithms/` (مثلاً `ucs_algorithm.dart`) يرث من `SearchAlgorithm` وينفذ `solve(...)` (ويمكن تصديره اختيارياً في `ai_engine.dart`).
      2. إضافة سطر واحد (`UcsAlgorithm(),`) داخل `AlgorithmRegistry.registeredAlgorithms` في `lib/ai_engine/algorithm_registry.dart`.
      وستظهر الخوارزمية فوراً في القائمة ومرشحات الفئات وبطاقة الشرح المتحرك (حيث `ucsCostWave` جاهزة أصلاً) ولوحة Benchmark!
    - **الدليل من الكود:** `lib/ai_engine/algorithm_registry.dart -> AlgorithmRegistry.registeredAlgorithms` و`lib/ai_engine/base_algorithm.dart -> ExplainerAnimationType.ucsCostWave`.

18. **السؤال:** لماذا كتبتم محرك الذكاء الاصطناعي بـ Pure Dart مع `Isolate.run` بدلاً من سيرفر Python (Flask/FastAPI)؟
    - **الإجابة النموذجية الواثقة:** ثلاث مزايا حاسمة: ١) **العمل 100% Offline** على الموبايل وسطح المكتب دون سيرفر أو إنترنت أو مشاكل اتصال في قاعة المناقشة؛ ٢) **أداء قريب من Native** بفضل Dart AOT Compilation مع صفر تكلفة Serialization لـ HTTP/JSON؛ ٣) **تشغيل غير مُجمِّد للواجهة** لأن `Isolate.run` ينفذ البحث والـ Benchmark على خيط (Thread) منفصل عن UI Thread.
    - **الدليل من الكود:** `lib/ai_engine/isolate_runner.dart -> AiEngineRunner.solveInBackground()` و`benchmarkAllInBackground()`.

19. **السؤال:** كيف ضمنتم عمل الواجهة بالكامل بالعربية (RTL) دون أن تنعكس إحداثيات رقعة الشطرنج (`a` إلى `f`)؟
    - **الإجابة النموذجية الواثقة:** على مستوى `MaterialApp` في `app.dart` ينعكس اتجاه التطبيق كله تلقائياً إلى `TextDirection.rtl` عند اختيار العربية، بينما غلّفنا الرقعة نفسها وإحداثياتها في `InteractiveChessBoard` بودجت صريح `Directionality(textDirection: TextDirection.ltr, ...)` (ونفس الشيء لرسوم الشرح المتحركة في `AlgorithmExplainerCanvas`) حتى تبقى الأعمدة `a..f` من اليسار لليمين وفق معيار الشطرنج الدولي.
    - **الدليل من الكود:** `lib/features/board_setup/widgets/chess_board_widget.dart -> InteractiveChessBoard.build()` و`lib/features/explainer/widgets/algorithm_explainer_painter.dart -> AlgorithmExplainerCanvas.build()`.

20. **السؤال:** كيف تحقّقتم علمياً من صحة قوانين الشطرنج وأن `IDS` و`IDA*` و`A*` تطابق أمثلية `BFS`؟
    - **الإجابة النموذجية الواثقة:** بنينا حزمة اختبارات وحدة آلية في `test/ai_engine_test.dart` (11 اختباراً تغطي كل النواة): تختبر انعكاس الإحداثيات، وتكافؤ حالات `KRRK` المبدّلة، وحجب الأشعة وأشعة X-ray وأكل القطع غير المحمية، والكش مات والـ Stalemate لكل النهايات، وحالات عدم القانونية التسع، وقبولية `endgameHeuristic`، ثم تثبت برمجياً تسجيل الخوارزميات السبع عبر الفئات الأربع ومطابقة `solutionCost` لـ `IDS` و`IDA*` و`A*` مع `BFS`، مع التحقق من ذاكرة `IDS`/`IDA*` الخطية (`< BFS`) وذاكرة `Hill Climbing` الثابتة (`== 1`) وتشغيل `benchmarkAllInBackground`.
    - **الدليل من الكود:** `test/ai_engine_test.dart` (مجموعات `SearchModels & BoardState`، `MovesEngine chess rules`، و`Heuristics, Registry & Solvers`).

---

## القسم ٥: توزيع الأدوار وخطة العرض السريعة (3-Minute Viva Game Plan)

خطة محكمة لزميلين لتقديم عرض واثق ومقنع خلال ٣ دقائق (١٨٠ ثانية) مع عرض حي للتطبيق:

### 👤 الزميل ١ (الدقيقة 0:00 — 1:30): الإطار الأكاديمي + محرك القواعد + Uninformed & Informed
- **٠:٠٠ – ٠:٣٠ (التعريف والصياغة):** تقديم مشكلة نهايات الشطرنج `6×6` (`KRK`, `KQK`, `KRRK`, `KRBK`, `Custom`)، شرح لماذا الوكيل **Goal-Based** ولماذا البيئة **Single-Agent & Deterministic** بفضل `BlackPolicy`، وعرض جدول **PEAS** باختصار.
- **٠:٣٠ – ١:٠٠ (محرك القواعد والتقدير):** شرح سريع لدورة `MovesEngine.getSuccessors` (دمج نقلة الأبيض + رد الأسود + قصّ الـ Stalemate + أشعة X-ray) وشرح معادلة `endgameHeuristic` ولماذا هي **Admissible**.
- **١:٠٠ – ١:٣٠ (أول ٥ خوارزميات + عرض حي سريع):** استعراض الفارق بين `BFS` و`DFS` و`IDS` (Uninformed) ثم `Greedy` و`A*` (Informed)، مع تشغيل `A*` على التطبيق وإبراز التوجيه التكتيكي وشرح `g/h/f` الحي.

### 👤 الزميل ٢ (الدقيقة 1:30 — 3:00): Memory-Bounded & Local + المعمارية + Benchmark الحي
- **١:٣٠ – ٢:٠٠ (`IDA*` و`Hill Climbing`):** شرح كيف تحل `IDA*` مشكلة الذاكرة الأسّية في `A*` عبر عتبات `f` وذاكرة `O(b · d)`، وكيف تُظهر `Hill Climbing` ذاكرة `O(1)` ومخاطرة القمم المحلية والهضاب.
- **٢:٠٠ – ٢:٣٠ (العرض الحي للـ Benchmark):** الضغط على **"قارن كل الخوارزميات (Compare All)"** على وضع جاهز (`KRK Default` أو `Mate in 2`)، الإشارة إلى بطاقات الفائزين والجدول والرسم البياني (انخفاض `Expanded` في `A*` وانخفاض `Frontier` في `IDS`/`IDA*`/`Hill Climbing`) ثم النقر على أحد الصفوف لإعادة تشغيل حله على الرقعة.
- **٢:٣٠ – ٣:٠٠ (المعمارية والختام):** إبراز أن المحرك **100% Pure Dart + `Isolate.run`** دون إنترنت، وشرح ميزة الـ **Plug-and-Play Registry** (إضافة خوارزمية جديدة بملف واحد وسطر في `AlgorithmRegistry` دون لمس أي واجهة) مع الإشارة إلى اختبارات `test/ai_engine_test.dart` الجاهزة للإجابة على أي سؤال.
