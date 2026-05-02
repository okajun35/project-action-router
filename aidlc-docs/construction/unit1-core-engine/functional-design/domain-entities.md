# Unit 1: Core Engine — ドメインエンティティ定義

## 入力エンティティ

### Issue（チケット）

```typescript
interface Issue {
  id: string                    // "#101"
  title: string                 // "API設計レビュー"
  status: IssueStatus           // "open" | "in_progress" | "in_review" | "blocked" | "done"
  assignee: string | null       // "tanaka" | null
  due_date: string | null       // "2026-05-15" | null (ISO date)
  created_at: string            // "2026-05-01T09:00:00Z"
  updated_at: string            // "2026-05-10T14:30:00Z"
  status_changed_at: string     // "2026-05-05T10:00:00Z"
  blocked_since: string | null  // "2026-05-08T00:00:00Z" | null
  dependencies: string[]        // ["#102", "#103"] (このチケットが完了しないと着手できないチケット)
  labels: string[]              // ["api", "backend", "review"]
  comments: Comment[]
  priority: "high" | "medium" | "low"
}

type IssueStatus = "open" | "in_progress" | "in_review" | "blocked" | "done"

interface Comment {
  author: string
  text: string
  created_at: string
}
```

### Conversation（会話ログ）

```typescript
interface Conversation {
  id: string                    // "conv-001"
  source: "slack" | "teams"
  channel: string               // "#dev-api"
  participants: string[]        // ["tanaka", "suzuki"]
  messages: Message[]
  related_issues: string[]      // ["#101"]
}

interface Message {
  author: string
  text: string
  timestamp: string
}
```

### Role（体制図）

```typescript
interface Role {
  name: string                  // "tanaka"
  display_name: string          // "田中"
  role: RoleType                // "TechLead"
  area: string                  // "API設計"
  reports_to: string            // "pm_yamazaki"
  skills: string[]              // ["API設計", "Go", "AWS"]
}

type RoleType = "PM" | "PO" | "PdM" | "TechLead" | "Developer" | "QA" | "Sponsor" | "Customer"
```

### Milestone（マイルストーン）

```typescript
interface Milestone {
  name: string                  // "API完成"
  due_date: string              // "2026-05-20"
  related_issues: string[]      // ["#101", "#102", "#103"]
}
```

### Config（設定）

```typescript
interface Config {
  reference_date: string        // "2026-05-15" — 基準日（「今日」として扱う日付）
  weights: {
    impact: number              // 0.40
    urgency: number             // 0.30
    decision_need: number       // 0.20
    actor_leverage: number      // 0.10
  }
  normalization_max: {
    delay_days: number          // 30
    stagnation_days: number     // 14
    blocked_days: number        // 14
    decision_age_days: number   // 14
    downstream_count: number    // 10
    downstream_depth: number    // 5
  }
  escalation_thresholds: {
    decision_age_report: number     // 2 (日)
    decision_age_consult: number    // 5 (日)
    decision_age_escalate: number   // 5 (日超)
  }
  scoring_coefficients: {
    impact: ImpactCoefficients
    urgency: UrgencyCoefficients
    decision_need: DecisionNeedCoefficients
    actor_leverage: ActorLeverageCoefficients
  }
}
```

---

## 中間エンティティ

### ContextPacket

```typescript
interface ContextPacket {
  project: string
  reference_date: string
  issues: Issue[]
  conversations: Conversation[]
  roles: Role[]
  milestones: Milestone[]
  dependency_graph: DependencyGraph
  config: Config
}

interface DependencyGraph {
  nodes: string[]               // ["#101", "#102", "#103"]
  edges: DependencyEdge[]
}

interface DependencyEdge {
  from: string                  // "#101" (ブロックしている側)
  to: string                    // "#102" (ブロックされている側)
  type: "blocks"
}
```

### DecisionSignal（判断待ちシグナル）

```typescript
interface DecisionSignal {
  issue_id: string
  decision_required: boolean
  decision_age_days: number
  option_count_detected: number   // A案/B案 → 2
  ambiguity_signal: boolean
  review_waiting_signal: boolean
  approval_waiting_signal: boolean
  detected_keywords: string[]     // ["判断待ち", "A案", "B案"]
  source: "keyword"               // P0 はキーワードのみ
  confidence: "high" | "medium" | "low"
}
```

### MetricResult（指標計算結果）

```typescript
interface MetricResult {
  issue_id: string
  block_type: BlockType
  state_metrics: StateMetrics       // A
  impact_metrics: ImpactMetrics     // B
  decision_metrics: DecisionMetrics // C
  risk_metrics: RiskMetrics         // D
}

type BlockType = "issue" | "risk" | "decision" | "dependency"

interface StateMetrics {
  delay_days: number              // 期限からの遅延日数（負=余裕あり）
  status_stagnation_days: number  // ステータス未変更日数
  blocked_days: number            // ブロック状態の日数
  last_updated_days: number       // 最終更新からの日数
  due_date_missing: boolean
  assignee_missing: boolean
}

interface ImpactMetrics {
  downstream_count: number        // 後続タスク数
  downstream_depth: number        // 何段先まで影響するか
  free_float: number              // 後続に影響せず遅れられる余裕（日）
  total_float: number             // 全体納期に影響せず遅れられる余裕（日）
  critical_path_flag: boolean     // total_float <= 0
  milestone_days_left: number     // 最も近いマイルストーンまでの残日数
  release_impact: boolean         // リリース対象マイルストーンに影響するか
  circular_dependency: boolean    // 循環依存に含まれるか
}

interface DecisionMetrics {
  decision_required: boolean
  decision_age_days: number
  option_count_detected: number
  ambiguity_signal: boolean
  review_waiting_signal: boolean
  approval_waiting_signal: boolean
}

interface RiskMetrics {
  customer_visible: number        // 0-1 (Level 2: キーワード検出 or Level 3: デフォルト)
  quality_risk: number            // 0-1
  scope_impact: number            // 0-1
  cost_impact: number             // 0-1
  delivery_impact: number         // 0-1 (自動計算可能)
  risk_probability: number        // 0-1
  risk_impact: number             // 0-1
}
```

---

## 出力エンティティ

### ScoredItem

```typescript
interface ScoredItem {
  issue_id: string
  block_type: BlockType
  metrics: MetricResult
  sub_scores: SubScores
  priority_score: number          // 0-100
  confidence: ConfidenceLevel
}

interface SubScores {
  impact: number                  // 0-100
  urgency: number                 // 0-100
  decision_need: number           // 0-100
  actor_leverage: number          // 0-100 (P0 では簡易版)
}

type ConfidenceLevel = "high" | "medium" | "low"
```

### ClassifiedAction

```typescript
interface ClassifiedAction {
  issue_id: string
  issue_title: string
  block_type: BlockType
  priority_score: number
  confidence: ConfidenceLevel
  primary_classification: Classification
  secondary_classifications: Classification[]
  evidence: Evidence[]
  reason_tags: string[]
}

type Classification =
  | "escalation"
  | "consult"
  | "share"
  | "report"
  | "hold"
  | "no_action"

interface Evidence {
  source: string                  // "チケット#101のコメント"
  detail: string                  // "5日間ステータス未変更"
  metric: string                  // "status_stagnation_days: 5"
}
```

### ActionQueueResponse（API レスポンス）

```typescript
interface ActionQueueResponse {
  project: string
  reference_date: string
  generated_at: string
  total_issues: number
  action_count: number            // no_action を除いた件数
  actions: ClassifiedAction[]     // priority_score 降順
  summary: {
    escalation: number
    consult: number
    share: number
    report: number
    hold: number
    no_action: number
  }
}
```
