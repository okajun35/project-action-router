# Project Action Router — コンポーネントメソッド定義

> 注: 詳細なビジネスロジックは Functional Design（CONSTRUCTION フェーズ）で定義する。ここではメソッドシグネチャと高レベルの目的のみ。

## C1: Sample Adapter Layer

```typescript
// 各 Adapter は共通インターフェースを実装
interface DataAdapter<T> {
  load(source: string): Promise<T[]>
  validate(data: T[]): ValidationResult
  normalize(data: T[]): T[]
}

// sample-issue-json-adapter
loadIssues(s3Key: string): Promise<Issue[]>

// sample-conversation-json-adapter
loadConversations(s3Key: string): Promise<Conversation[]>

// sample-org-yaml-adapter
loadRoles(s3Key: string): Promise<Role[]>

// sample-milestone-json-adapter
loadMilestones(s3Key: string): Promise<Milestone[]>
```

## C2: Context Packet Builder

```typescript
buildContextPacket(
  issues: Issue[],
  conversations: Conversation[],
  roles: Role[],
  milestones: Milestone[]
): ContextPacket

buildDependencyGraph(issues: Issue[]): DependencyGraph
// 隣接リスト（edges 配列）で構築

classifyBlockType(issue: Issue, signals: DecisionSignal[]): BlockType
// Issue | Risk | Decision | Dependency に初期分類
```

## C3: Metric Calculator

```typescript
calculateStateMetrics(issue: Issue): StateMetrics
// A. delay_days, status_stagnation_days, blocked_days, etc.

calculateImpactMetrics(issue: Issue, graph: DependencyGraph): ImpactMetrics
// B. downstream_count, downstream_depth, free_float, total_float, etc.

calculateDecisionMetrics(issue: Issue, signals: DecisionSignal[]): DecisionMetrics
// C. decision_required, decision_age_days, option_count_detected, etc.

calculateRiskMetrics(issue: Issue): RiskMetrics
// D. customer_visible, quality_risk, scope_impact, etc.

calculateRoleMetrics(issue: Issue, roles: Role[], graph: DependencyGraph): RoleMetrics
// E. role_match, block_resolution_power, etc. (P1c)

calculateValueImpact(issue: Issue): ValueImpactMetrics
// F. customer_value_impact, business_value_impact, etc. (P1c)

calculateAll(contextPacket: ContextPacket): MetricResult[]
```

## C4: Scorer

```typescript
calculateSubScores(metrics: MetricResult): SubScores
// { impact, urgency, decisionNeed, actorLeverage }

calculatePriorityScore(subScores: SubScores, weights: Weights): number
// PM Action Priority = W_impact * Impact + W_urgency * Urgency + ...

calculateConfidence(metrics: MetricResult): ConfidenceLevel
// high | medium | low（別軸）

scoreAll(metricResults: MetricResult[], config: Config): ScoredItem[]
```

## C5: Action Classifier

```typescript
classify(scoredItem: ScoredItem, config: Config): Classification
// 報告 | 共有 | 相談 | エスカレーション | 保留 | 通知不要

applyEscalationRules(scoredItem: ScoredItem): Classification
// 優先順位付きフォールスルー

applyTimeEscalation(classification: Classification, decisionAgeDays: number, config: Config): Classification
// 時間経過による自動昇格 (P1b)

attachEvidence(classification: Classification, metrics: MetricResult): ClassifiedAction
// evidence / reason tags の付与

classifyAll(scoredItems: ScoredItem[], config: Config): ClassifiedAction[]
```

## C6: Action Router

```typescript
determineRecipients(action: ClassifiedAction, roles: Role[]): RecommendedRecipient[]

determineDecisionOwner(action: ClassifiedAction, roles: Role[]): DecisionOwner
// PM | PO | TechLead | Sponsor | Customer

calculateDecisionDeadline(action: ClassifiedAction, milestones: Milestone[]): DecisionDeadline
// { decision_needed_by, latest_decision_date, decision_slack_days }

rankByResolutionPower(recipients: RecommendedRecipient[], graph: DependencyGraph): RecommendedRecipient[]
// block_resolution_power 順にソート

routeAll(actions: ClassifiedAction[], contextPacket: ContextPacket): RoutedAction[]
```

## C7: Escalation Package Builder

```typescript
buildPackage(action: RoutedAction, contextPacket: ContextPacket): EscalationPackage
// 7 項目: what, impact, deadline, owner, options, recommendation, neglect_scenario

buildDecisionOptions(action: RoutedAction, conversations: Conversation[]): DecisionOption[]
// A案/B案 + pros/cons + recommended

buildNeglectScenario(action: RoutedAction, graph: DependencyGraph): string
// 放置した場合の影響（機械的計算 + テキスト化）
```

## C8: Message Generator

```typescript
generateMessage(action: RoutedAction, template?: string): Promise<GeneratedMessage>
// Bedrock で文面生成。Anti-Blame Design 準拠

generateFallbackMessage(action: RoutedAction): GeneratedMessage
// Bedrock 障害時のテンプレートベース文面

generateEscalationMessage(pkg: EscalationPackage): Promise<GeneratedMessage>
// Escalation Package 用の文面
```

## C9: Decision Wait Detector

```typescript
detectByKeyword(conversations: Conversation[]): DecisionSignal[]
// キーワードベース検出（P0）

detectByLLM(conversations: Conversation[]): Promise<DecisionSignal[]>
// Bedrock による検出（P1a）

detect(conversations: Conversation[], useLLM: boolean): Promise<DecisionSignal[]>
// 統合メソッド。useLLM=false で Fallback
```

## C10-C12: フロントエンド（React）

```typescript
// C10: PM Dashboard
<ActionQueue actions={RoutedAction[]} />
<ActionDetail action={RoutedAction} />
<EscalationPackageView pkg={EscalationPackage} />
<MessagePreview message={GeneratedMessage} />

// C11: Member View
<MemberSelector members={Role[]} />
<MemberActions actions={RoutedAction[]} member={Role} />

// C12: Chat Interface (Phase 2)
<ChatPanel context={RoutedAction[]} />
```

## C13: Config Loader

```typescript
loadConfig(s3Key: string): Promise<Config>
validateConfig(config: Config): ValidationResult
getDefaultConfig(): Config
```
