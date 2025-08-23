// API Types
export interface CodeAnalysisRequest {
  code: string
  language?: string
  problem_title?: string
  problem_description?: string
  constraints?: string
  tests?: string
  user_id?: string
  session_id?: string
}

export interface Suggestion {
  title: string
  detail: string
  type: 'complexity' | 'style' | 'logic' | 'optimization'
  severity: 'low' | 'medium' | 'high' | 'critical'
  code_edit?: string
  line_number?: number
}

export interface ExplainResponse {
  summary: string
  complexity: {
    time: string
    space: string
  }
  issues: string[]
  improvements: string[]
  next_steps: string[]
  resources: Array<{
    title: string
    url: string
  }>
  confidence_score?: number
}

export interface CodeAnalysisResponse {
  suggestions: Suggestion[]
  explanation: ExplainResponse
  analysis_id: string
  timestamp: string
  processing_time: number
}

// WebSocket Types
export interface WebSocketMessage {
  type: string
  data: any
  client_id?: string
  timestamp?: number
}

export interface WebSocketConnectionStatus {
  status: 'connecting' | 'connected' | 'disconnected' | 'error'
}

// Problem Types
export interface Problem {
  id: string
  title: string
  description: string
  difficulty: 'Easy' | 'Medium' | 'Hard'
  tags: string[]
  examples: Array<{
    input: string
    output: string
    explanation?: string
  }>
  constraints?: string
  starterCode?: string
  timeComplexity?: string
  spaceComplexity?: string
  popularity: number
  successRate: number
}

// User Progress Types
export interface UserStats {
  totalSolved: number
  weekStreak: number
  averageScore: number
  totalTime: number
}

export interface TopicProgress {
  topic: string
  solved: number
  total: number
}

export interface DifficultyData {
  name: string
  value: number
  color: string
}

export interface Achievement {
  id: number
  title: string
  description: string
  icon: string
  earned: boolean
}

export interface RecentActivity {
  problem: string
  difficulty: string
  status: 'Solved' | 'Attempted'
  time: string
  score: number
}

// Chart Data Types
export interface ProgressChartData {
  date: string
  problems: number
  accuracy: number
}

// Component Props Types
export interface CodeEditorProps {
  problem: Problem | null
}

export interface ProblemSelectorProps {
  onSelectProblem: (problem: Problem) => void
  selectedProblem: Problem | null
}

export interface FeedbackPanelProps {
  suggestions: Suggestion[]
  explanation: ExplainResponse | null
  isLoading: boolean
}

// Utility Types
export type Theme = 'light' | 'dark'
export type Language = 'python' | 'javascript' | 'java' | 'cpp'
export type TabType = 'suggestions' | 'analysis' | 'resources'
export type DashboardTab = 'overview' | 'progress' | 'achievements'