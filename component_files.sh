#!/bin/bash

# This script creates all the React component files with the provided code
# Run this after the main setup script

echo "📦 Creating React component files..."

cd ai-coding-coach/frontend/src

# Create app layout and page
cat > app/layout.tsx << 'EOF'
import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'
import { Toaster } from 'react-hot-toast'

const inter = Inter({ subsets: ['latin'] })

export const metadata: Metadata = {
  title: 'AI Coding Coach - Intelligent Programming Mentor',
  description: 'Master coding interviews with personalized AI feedback and real-time assistance',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body className={`${inter.className} bg-gray-50 dark:bg-gray-900`}>
        {children}
        <Toaster 
          position="top-right"
          toastOptions={{
            duration: 4000,
            style: {
              background: '#363636',
              color: '#fff',
            },
          }}
        />
      </body>
    </html>
  )
}
EOF

cat > app/page.tsx << 'EOF'
'use client'

import { useState } from 'react'
import { Navbar } from '@/components/layout/Navbar'
import { CodeEditor } from '@/components/editor/CodeEditor'
import { FeedbackPanel } from '@/components/editor/FeedbackPanel'
import { Dashboard } from '@/components/dashboard/Dashboard'
import { ProblemSelector } from '@/components/editor/ProblemSelector'
import { Brain, Code, TrendingUp, Users } from 'lucide-react'

export default function Home() {
  const [activeTab, setActiveTab] = useState<'code' | 'dashboard'>('code')
  const [selectedProblem, setSelectedProblem] = useState(null)

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-white to-purple-50 dark:from-gray-900 dark:via-gray-800 dark:to-gray-900">
      <Navbar />
      
      {/* Hero Section */}
      <section className="relative overflow-hidden bg-gradient-to-r from-blue-600 to-purple-600 text-white">
        <div className="absolute inset-0 bg-black/20"></div>
        <div className="relative container mx-auto px-4 py-20">
          <div className="text-center max-w-4xl mx-auto">
            <h1 className="text-5xl md:text-6xl font-bold mb-6 bg-gradient-to-r from-yellow-300 to-pink-300 bg-clip-text text-transparent">
              AI Coding Coach
            </h1>
            <p className="text-xl md:text-2xl mb-8 text-blue-100">
              Master coding interviews with personalized AI feedback and real-time assistance
            </p>
            <div className="flex flex-wrap justify-center gap-4 mb-12">
              <div className="flex items-center gap-2 bg-white/10 rounded-full px-4 py-2">
                <Brain className="w-5 h-5" />
                <span>Real-time AI Suggestions</span>
              </div>
              <div className="flex items-center gap-2 bg-white/10 rounded-full px-4 py-2">
                <Code className="w-5 h-5" />
                <span>Deep Code Analysis</span>
              </div>
              <div className="flex items-center gap-2 bg-white/10 rounded-full px-4 py-2">
                <TrendingUp className="w-5 h-5" />
                <span>Progress Tracking</span>
              </div>
            </div>
            <div className="flex flex-col sm:flex-row gap-4 justify-center">
              <button
                onClick={() => setActiveTab('code')}
                className="bg-white text-blue-600 hover:bg-blue-50 px-8 py-4 rounded-lg font-semibold text-lg transition-all transform hover:scale-105 shadow-lg"
              >
                Start Coding
              </button>
              <button
                onClick={() => setActiveTab('dashboard')}
                className="bg-transparent border-2 border-white hover:bg-white/10 px-8 py-4 rounded-lg font-semibold text-lg transition-all"
              >
                View Dashboard
              </button>
            </div>
          </div>
        </div>
      </section>

      {/* Main Content */}
      <section className="container mx-auto px-4 py-8">
        {activeTab === 'code' ? (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            <div className="lg:col-span-1">
              <ProblemSelector 
                onSelectProblem={setSelectedProblem}
                selectedProblem={selectedProblem}
              />
            </div>
            <div className="lg:col-span-2 grid grid-cols-1 xl:grid-cols-2 gap-6">
              <div className="xl:col-span-1">
                <CodeEditor problem={selectedProblem} />
              </div>
              <div className="xl:col-span-1">
                <FeedbackPanel />
              </div>
            </div>
          </div>
        ) : (
          <Dashboard />
        )}
      </section>

      {/* Features Section */}
      <section className="bg-white dark:bg-gray-800 py-20">
        <div className="container mx-auto px-4">
          <h2 className="text-4xl font-bold text-center mb-12 text-gray-900 dark:text-white">
            Why Choose AI Coding Coach?
          </h2>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            <div className="text-center p-6 bg-gradient-to-br from-blue-50 to-blue-100 dark:from-blue-900/20 dark:to-blue-800/20 rounded-xl">
              <Brain className="w-16 h-16 text-blue-600 mx-auto mb-4" />
              <h3 className="text-xl font-semibold mb-3 text-gray-900 dark:text-white">Real-time AI Assistance</h3>
              <p className="text-gray-600 dark:text-gray-300">
                Get instant suggestions while coding, like having an expert mentor beside you
              </p>
            </div>
            <div className="text-center p-6 bg-gradient-to-br from-purple-50 to-purple-100 dark:from-purple-900/20 dark:to-purple-800/20 rounded-xl">
              <Code className="w-16 h-16 text-purple-600 mx-auto mb-4" />
              <h3 className="text-xl font-semibold mb-3 text-gray-900 dark:text-white">Deep Analysis</h3>
              <p className="text-gray-600 dark:text-gray-300">
                Understand complexity, identify issues, and get personalized improvement suggestions
              </p>
            </div>
            <div className="text-center p-6 bg-gradient-to-br from-green-50 to-green-100 dark:from-green-900/20 dark:to-green-800/20 rounded-xl">
              <TrendingUp className="w-16 h-16 text-green-600 mx-auto mb-4" />
              <h3 className="text-xl font-semibold mb-3 text-gray-900 dark:text-white">Progress Tracking</h3>
              <p className="text-gray-600 dark:text-gray-300">
                Monitor your growth with detailed analytics and personalized learning paths
              </p>
            </div>
          </div>
        </div>
      </section>
    </div>
  )
}
EOF

# Create globals.css with all the styling
cat > app/globals.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

:root {
  --foreground-rgb: 0, 0, 0;
  --background-start-rgb: 214, 219, 220;
  --background-end-rgb: 255, 255, 255;
}

@media (prefers-color-scheme: dark) {
  :root {
    --foreground-rgb: 255, 255, 255;
    --background-start-rgb: 0, 0, 0;
    --background-end-rgb: 0, 0, 0;
  }
}

body {
  color: rgb(var(--foreground-rgb));
  background: linear-gradient(
      to bottom,
      transparent,
      rgb(var(--background-end-rgb))
    )
    rgb(var(--background-start-rgb));
}

/* Custom scrollbar */
::-webkit-scrollbar {
  width: 8px;
  height: 8px;
}

::-webkit-scrollbar-track {
  background: #f1f5f9;
  border-radius: 10px;
}

::-webkit-scrollbar-thumb {
  background: #cbd5e1;
  border-radius: 10px;
}

::-webkit-scrollbar-thumb:hover {
  background: #94a3b8;
}

.dark ::-webkit-scrollbar-track {
  background: #374151;
}

.dark ::-webkit-scrollbar-thumb {
  background: #6b7280;
}

.dark ::-webkit-scrollbar-thumb:hover {
  background: #9ca3af;
}

/* Line clamp utility for text truncation */
.line-clamp-2 {
  overflow: hidden;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.line-clamp-3 {
  overflow: hidden;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
}

/* Custom animations */
@keyframes slideInFromTop {
  0% {
    transform: translateY(-100%);
    opacity: 0;
  }
  100% {
    transform: translateY(0);
    opacity: 1;
  }
}

@keyframes fadeInUp {
  0% {
    opacity: 0;
    transform: translateY(20px);
  }
  100% {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: 0.5;
  }
}

.animate-slide-in-top {
  animation: slideInFromTop 0.5s ease-out;
}

.animate-fade-in-up {
  animation: fadeInUp 0.6s ease-out;
}

.animate-pulse-slow {
  animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
}

/* Focus states */
.focus-ring {
  @apply focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 dark:focus:ring-offset-gray-800;
}

/* Button variants */
.btn-primary {
  @apply bg-blue-600 hover:bg-blue-700 focus:bg-blue-700 active:bg-blue-800 text-white font-medium py-2 px-4 rounded-lg transition-colors duration-200 focus-ring;
}

.btn-secondary {
  @apply bg-gray-200 hover:bg-gray-300 focus:bg-gray-300 active:bg-gray-400 dark:bg-gray-700 dark:hover:bg-gray-600 dark:focus:bg-gray-600 dark:active:bg-gray-500 text-gray-900 dark:text-white font-medium py-2 px-4 rounded-lg transition-colors duration-200 focus-ring;
}

/* Code syntax highlighting improvements */
.code-block {
  @apply bg-gray-100 dark:bg-gray-800 rounded-lg p-4 font-mono text-sm overflow-x-auto;
}

/* Responsive design helpers */
@media (max-width: 640px) {
  .mobile-hide {
    display: none;
  }
}

@media (min-width: 641px) {
  .mobile-only {
    display: none;
  }
}
EOF

# Create TypeScript types
cat > types/index.ts << 'EOF'
// API Types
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
EOF

# Create API Service
cat > services/apiService.ts << 'EOF'
const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000'

interface CodeAnalysisRequest {
  code: string
  language?: string
  problem_title?: string
  problem_description?: string
  constraints?: string
  tests?: string
  user_id?: string
  session_id?: string
}

interface Suggestion {
  title: string
  detail: string
  type: 'complexity' | 'style' | 'logic' | 'optimization'
  severity: 'low' | 'medium' | 'high' | 'critical'
  code_edit?: string
  line_number?: number
}

interface ExplainResponse {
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

interface CodeAnalysisResponse {
  suggestions: Suggestion[]
  explanation: ExplainResponse
  analysis_id: string
  timestamp: string
  processing_time: number
}

class ApiService {
  private baseUrl: string

  constructor(baseUrl: string = API_BASE_URL) {
    this.baseUrl = baseUrl
  }

  private async makeRequest<T>(
    endpoint: string, 
    options: RequestInit = {}
  ): Promise<T> {
    const url = `${this.baseUrl}${endpoint}`
    
    const defaultHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    }

    const config: RequestInit = {
      headers: { ...defaultHeaders, ...options.headers },
      ...options,
    }

    try {
      const response = await fetch(url, config)
      
      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}))
        throw new Error(
          errorData.detail || 
          `HTTP error! status: ${response.status}`
        )
      }

      return await response.json()
    } catch (error) {
      if (error instanceof Error) {
        throw error
      }
      throw new Error('Network error occurred')
    }
  }

  // Health check
  async checkHealth(): Promise<{ status: string; service: string }> {
    return this.makeRequest('/health')
  }

  // Full code analysis
  async analyzeCode(request: CodeAnalysisRequest): Promise<CodeAnalysisResponse> {
    return this.makeRequest('/api/v1/analyze', {
      method: 'POST',
      body: JSON.stringify(request),
    })
  }

  // Get suggestions only
  async getSuggestions(request: CodeAnalysisRequest): Promise<Suggestion[]> {
    return this.makeRequest('/api/v1/suggest', {
      method: 'POST',
      body: JSON.stringify(request),
    })
  }

  // Get explanation only
  async getExplanation(request: CodeAnalysisRequest): Promise<ExplainResponse> {
    return this.makeRequest('/api/v1/explain', {
      method: 'POST',
      body: JSON.stringify(request),
    })
  }

  // Check analysis service health
  async checkAnalysisHealth(): Promise<{
    status: string
    services: {
      cursor: { status: string; api_key_configured: boolean; service: string }
      gpt: { status: string; api_key_configured: boolean; service: string }
    }
  }> {
    return this.makeRequest('/api/v1/health')
  }

  // Generic method for custom endpoints
  async request<T>(endpoint: string, options: RequestInit = {}): Promise<T> {
    return this.makeRequest<T>(endpoint, options)
  }
}

export const apiService = new ApiService()
EOF

# Create WebSocket Hook
cat > hooks/useWebSocket.ts << 'EOF'
import { useState, useEffect, useCallback, useRef } from 'react'

interface WebSocketMessage {
  type: string
  data: any
  client_id?: string
  timestamp?: number
}

interface UseWebSocketReturn {
  connectionStatus: 'connecting' | 'connected' | 'disconnected' | 'error'
  sendMessage: (message: WebSocketMessage) => void
  lastMessage: WebSocketMessage | null
  reconnect: () => void
}

export function useWebSocket(url?: string): UseWebSocketReturn {
  const [connectionStatus, setConnectionStatus] = useState<'connecting' | 'connected' | 'disconnected' | 'error'>('disconnected')
  const [lastMessage, setLastMessage] = useState<WebSocketMessage | null>(null)
  const wsRef = useRef<WebSocket | null>(null)
  const reconnectTimeoutRef = useRef<NodeJS.Timeout | null>(null)
  const clientIdRef = useRef<string>(generateClientId())

  const wsUrl = url || `ws://localhost:8000/ws/${clientIdRef.current}`

  const connect = useCallback(() => {
    try {
      setConnectionStatus('connecting')
      
      // Close existing connection if any
      if (wsRef.current && wsRef.current.readyState === WebSocket.OPEN) {
        wsRef.current.close()
      }

      wsRef.current = new WebSocket(wsUrl)

      wsRef.current.onopen = () => {
        setConnectionStatus('connected')
        console.log('WebSocket connected')
        
        // Send session start message
        if (wsRef.current) {
          wsRef.current.send(JSON.stringify({
            type: 'session_start',
            client_id: clientIdRef.current,
            timestamp: Date.now()
          }))
        }
      }

      wsRef.current.onmessage = (event) => {
        try {
          const message = JSON.parse(event.data)
          setLastMessage(message)
          console.log('WebSocket message received:', message)
        } catch (error) {
          console.error('Failed to parse WebSocket message:', error)
        }
      }

      wsRef.current.onclose = (event) => {
        console.log('WebSocket closed:', event.code, event.reason)
        setConnectionStatus('disconnected')
        
        // Attempt to reconnect after 3 seconds if not manually closed
        if (!event.wasClean) {
          reconnectTimeoutRef.current = setTimeout(() => {
            connect()
          }, 3000)
        }
      }

      wsRef.current.onerror = (error) => {
        console.error('WebSocket error:', error)
        setConnectionStatus('error')
      }

    } catch (error) {
      console.error('Failed to connect WebSocket:', error)
      setConnectionStatus('error')
    }
  }, [wsUrl])

  const sendMessage = useCallback((message: WebSocketMessage) => {
    if (wsRef.current && wsRef.current.readyState === WebSocket.OPEN) {
      const messageWithMetadata = {
        ...message,
        client_id: clientIdRef.current,
        timestamp: Date.now()
      }
      
      try {
        wsRef.current.send(JSON.stringify(messageWithMetadata))
        console.log('WebSocket message sent:', messageWithMetadata)
      } catch (error) {
        console.error('Failed to send WebSocket message:', error)
      }
    } else {
      console.warn('WebSocket is not connected. Message not sent:', message)
    }
  }, [])

  const reconnect = useCallback(() => {
    if (reconnectTimeoutRef.current) {
      clearTimeout(reconnectTimeoutRef.current)
      reconnectTimeoutRef.current = null
    }
    connect()
  }, [connect])

  useEffect(() => {
    connect()

    return () => {
      if (reconnectTimeoutRef.current) {
        clearTimeout(reconnectTimeoutRef.current)
      }
      if (wsRef.current) {
        wsRef.current.close()
      }
    }
  }, [connect])

  return {
    connectionStatus,
    sendMessage,
    lastMessage,
    reconnect
  }
}

function generateClientId(): string {
  return `client_${Math.random().toString(36).substr(2, 9)}_${Date.now()}`
}
EOF

# Create Code Analysis Hook
cat > hooks/useCodeAnalysis.ts << 'EOF'
import { useState, useCallback } from 'react'
import { apiService } from '@/services/apiService'

interface Suggestion {
  title: string
  detail: string
  type: 'complexity' | 'style' | 'logic' | 'optimization'
  severity: 'low' | 'medium' | 'high' | 'critical'
  code_edit?: string
  line_number?: number
}

interface ExplainResponse {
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

interface CodeAnalysisRequest {
  code: string
  language?: string
  problem_title?: string
  problem_description?: string
  constraints?: string
  tests?: string
  user_id?: string
  session_id?: string
}

interface CodeAnalysisResponse {
  suggestions: Suggestion[]
  explanation: ExplainResponse
  analysis_id: string
  timestamp: string
  processing_time: number
}

interface UseCodeAnalysisReturn {
  suggestions: Suggestion[]
  explanation: ExplainResponse | null
  isLoading: boolean
  error: string | null
  analyzeCode: (request: CodeAnalysisRequest) => Promise<CodeAnalysisResponse>
  getSuggestions: (request: CodeAnalysisRequest) => Promise<Suggestion[]>
  getExplanation: (request: CodeAnalysisRequest) => Promise<ExplainResponse>
  clearResults: () => void
}

export function useCodeAnalysis(): UseCodeAnalysisReturn {
  const [suggestions, setSuggestions] = useState<Suggestion[]>([])
  const [explanation, setExplanation] = useState<ExplainResponse | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const analyzeCode = useCallback(async (request: CodeAnalysisRequest): Promise<CodeAnalysisResponse> => {
    setIsLoading(true)
    setError(null)
    
    try {
      const response = await apiService.analyzeCode(request)
      setSuggestions(response.suggestions)
      setExplanation(response.explanation)
      return response
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Code analysis failed'
      setError(errorMessage)
      throw new Error(errorMessage)
    } finally {
      setIsLoading(false)
    }
  }, [])

  const getSuggestions = useCallback(async (request: CodeAnalysisRequest): Promise<Suggestion[]> => {
    setIsLoading(true)
    setError(null)
    
    try {
      const newSuggestions = await apiService.getSuggestions(request)
      setSuggestions(newSuggestions)
      return newSuggestions
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Failed to get suggestions'
      setError(errorMessage)
      throw new Error(errorMessage)
    } finally {
      setIsLoading(false)
    }
  }, [])

  const getExplanation = useCallback(async (request: CodeAnalysisRequest): Promise<ExplainResponse> => {
    setIsLoading(true)
    setError(null)
    
    try {
      const newExplanation = await apiService.getExplanation(request)
      setExplanation(newExplanation)
      return newExplanation
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Failed to get explanation'
      setError(errorMessage)
      throw new Error(errorMessage)
    } finally {
      setIsLoading(false)
    }
  }, [])

  const clearResults = useCallback(() => {
    setSuggestions([])
    setExplanation(null)
    setError(null)
  }, [])

  return {
    suggestions,
    explanation,
    isLoading,
    error,
    analyzeCode,
    getSuggestions,
    getExplanation,
    clearResults
  }
}
EOF

# Create utility functions
cat > lib/utils.ts << 'EOF'
import { type ClassValue, clsx } from "clsx"
import { twMerge } from "tailwind-merge"

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function formatTimestamp(timestamp: string): string {
  return new Date(timestamp).toLocaleString()
}

export function formatDuration(seconds: number): string {
  if (seconds < 60) {
    return `${seconds}s`
  }
  const minutes = Math.floor(seconds / 60)
  const remainingSeconds = seconds % 60
  return `${minutes}m ${remainingSeconds}s`
}

export function generateClientId(): string {
  return `client_${Math.random().toString(36).substr(2, 9)}_${Date.now()}`
}

export function debounce<T extends (...args: any[]) => any>(
  func: T,
  wait: number
): (...args: Parameters<T>) => void {
  let timeout: NodeJS.Timeout | null = null
  
  return (...args: Parameters<T>) => {
    if (timeout) {
      clearTimeout(timeout)
    }
    
    timeout = setTimeout(() => {
      func(...args)
    }, wait)
  }
}

export function throttle<T extends (...args: any[]) => any>(
  func: T,
  limit: number
): (...args: Parameters<T>) => void {
  let inThrottle: boolean = false
  
  return (...args: Parameters<T>) => {
    if (!inThrottle) {
      func(...args)
      inThrottle = true
      setTimeout(() => {
        inThrottle = false
      }, limit)
    }
  }
}
EOF

echo "✅ All React component files created successfully!"
echo ""
echo "📁 Created files:"
echo "├── app/layout.tsx"
echo "├── app/page.tsx" 
echo "├── app/globals.css"
echo "├── types/index.ts"
echo "├── services/apiService.ts"
echo "├── hooks/useWebSocket.ts"
echo "├── hooks/useCodeAnalysis.ts"
echo "└── lib/utils.ts"
echo ""
echo "🎉 Frontend structure is now complete!"Request {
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

export interface CodeAnalysis