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