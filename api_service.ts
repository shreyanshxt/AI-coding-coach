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