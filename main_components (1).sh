#!/bin/bash

# Create the main component files based on the provided code
echo "🎨 Creating main component files..."

cd ai-coding-coach/frontend/src/components

# Create Navbar component
cat > layout/Navbar.tsx << 'EOF'
'use client'

import { useState } from 'react'
import { Brain, Menu, X, Sun, Moon } from 'lucide-react'

export function Navbar() {
  const [isMenuOpen, setIsMenuOpen] = useState(false)
  const [isDark, setIsDark] = useState(false)

  const toggleTheme = () => {
    setIsDark(!isDark)
    document.documentElement.classList.toggle('dark')
  }

  return (
    <nav className="bg-white/80 dark:bg-gray-900/80 backdrop-blur-md border-b border-gray-200 dark:border-gray-700 sticky top-0 z-50">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-between h-16">
          {/* Logo */}
          <div className="flex items-center space-x-2">
            <div className="bg-gradient-to-br from-blue-500 to-purple-600 p-2 rounded-lg">
              <Brain className="w-6 h-6 text-white" />
            </div>
            <span className="text-xl font-bold text-gray-900 dark:text-white">
              AI Coding Coach
            </span>
          </div>

          {/* Desktop Navigation */}
          <div className="hidden md:flex items-center space-x-6">
            <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 transition-colors">
              Practice
            </a>
            <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 transition-colors">
              Dashboard
            </a>
            <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 transition-colors">
              Resources
            </a>
            <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 transition-colors">
              Progress
            </a>
          </div>

          {/* Right side buttons */}
          <div className="hidden md:flex items-center space-x-4">
            <button
              onClick={toggleTheme}
              className="p-2 rounded-lg bg-gray-100 dark:bg-gray-800 text-gray-600 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-700 transition-colors"
            >
              {isDark ? <Sun className="w-5 h-5" /> : <Moon className="w-5 h-5" />}
            </button>
            <button className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-lg font-medium transition-colors">
              Sign In
            </button>
            <button className="bg-gradient-to-r from-purple-600 to-pink-600 hover:from-purple-700 hover:to-pink-700 text-white px-4 py-2 rounded-lg font-medium transition-all">
              Start Free
            </button>
          </div>

          {/* Mobile menu button */}
          <div className="md:hidden flex items-center space-x-2">
            <button
              onClick={toggleTheme}
              className="p-2 rounded-lg bg-gray-100 dark:bg-gray-800 text-gray-600 dark:text-gray-300"
            >
              {isDark ? <Sun className="w-5 h-5" /> : <Moon className="w-5 h-5" />}
            </button>
            <button
              onClick={() => setIsMenuOpen(!isMenuOpen)}
              className="p-2 rounded-lg bg-gray-100 dark:bg-gray-800 text-gray-600 dark:text-gray-300"
            >
              {isMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
            </button>
          </div>
        </div>

        {/* Mobile menu */}
        {isMenuOpen && (
          <div className="md:hidden py-4 border-t border-gray-200 dark:border-gray-700">
            <div className="flex flex-col space-y-3">
              <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 py-2">
                Practice
              </a>
              <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 py-2">
                Dashboard
              </a>
              <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 py-2">
                Resources
              </a>
              <a href="#" className="text-gray-600 dark:text-gray-300 hover:text-blue-600 dark:hover:text-blue-400 py-2">
                Progress
              </a>
              <div className="pt-2 space-y-2">
                <button className="w-full bg-blue-600 hover:bg-blue-700 text-white py-2 rounded-lg font-medium">
                  Sign In
                </button>
                <button className="w-full bg-gradient-to-r from-purple-600 to-pink-600 text-white py-2 rounded-lg font-medium">
                  Start Free
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </nav>
  )
}
EOF

# Create CodeEditor component
cat > editor/CodeEditor.tsx << 'EOF'
'use client'

import { useState, useEffect, useRef } from 'react'
import Editor from '@monaco-editor/react'
import { Play, Save, RotateCcw, Settings, Zap } from 'lucide-react'
import { useWebSocket } from '@/hooks/useWebSocket'
import { useCodeAnalysis } from '@/hooks/useCodeAnalysis'
import toast from 'react-hot-toast'

interface Problem {
  id: string
  title: string
  description: string
  constraints?: string
  examples: Array<{
    input: string
    output: string
    explanation?: string
  }>
  starterCode?: string
}

interface CodeEditorProps {
  problem: Problem | null
}

export function CodeEditor({ problem }: CodeEditorProps) {
  const [code, setCode] = useState('')
  const [language, setLanguage] = useState('python')
  const [isAnalyzing, setIsAnalyzing] = useState(false)
  const [realTimeSuggestions, setRealTimeSuggestions] = useState<string[]>([])
  const debounceRef = useRef<NodeJS.Timeout>()
  
  const { sendMessage, connectionStatus } = useWebSocket()
  const { analyzeCode, suggestions, explanation } = useCodeAnalysis()

  // Set starter code when problem changes
  useEffect(() => {
    if (problem?.starterCode) {
      setCode(problem.starterCode)
    } else if (problem) {
      // Generate basic starter code based on problem
      const starter = generateStarterCode(problem, language)
      setCode(starter)
    }
  }, [problem, language])

  // Real-time analysis with debouncing
  useEffect(() => {
    if (debounceRef.current) {
      clearTimeout(debounceRef.current)
    }

    debounceRef.current = setTimeout(() => {
      if (code.trim() && sendMessage) {
        sendMessage({
          type: 'code_change',
          data: { code, language, timestamp: Date.now() }
        })
      }
    }, 1000)

    return () => {
      if (debounceRef.current) {
        clearTimeout(debounceRef.current)
      }
    }
  }, [code, language, sendMessage])

  const handleRunCode = async () => {
    if (!code.trim()) {
      toast.error('Please write some code first!')
      return
    }

    setIsAnalyzing(true)
    try {
      await analyzeCode({
        code,
        language,
        problem_title: problem?.title,
        problem_description: problem?.description,
        constraints: problem?.constraints
      })
      toast.success('Code analyzed successfully!')
    } catch (error) {
      toast.error('Analysis failed. Please try again.')
    } finally {
      setIsAnalyzing(false)
    }
  }

  const handleSaveCode = () => {
    // Save to localStorage for now
    const savedCode = {
      code,
      language,
      problem: problem?.id,
      timestamp: Date.now()
    }
    if (typeof window !== 'undefined') {
      localStorage.setItem(`code_${problem?.id || 'draft'}`, JSON.stringify(savedCode))
    }
    toast.success('Code saved!')
  }

  const handleResetCode = () => {
    if (problem?.starterCode) {
      setCode(problem.starterCode)
    } else {
      setCode(generateStarterCode(problem, language))
    }
    toast.success('Code reset to starter template')
  }

  const generateStarterCode = (problem: Problem | null, lang: string): string => {
    if (lang === 'python') {
      return `def solution():\n    # Your solution here\n    pass\n\n# Test your solution\nif __name__ == "__main__":\n    result = solution()\n    print(result)`
    }
    if (lang === 'javascript') {
      return `function solution() {\n    // Your solution here\n}\n\n// Test your solution\nconsole.log(solution());`
    }
    if (lang === 'java') {
      return `public class Solution {\n    public static void main(String[] args) {\n        // Your solution here\n    }\n}`
    }
    return '// Start coding here...'
  }

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-lg overflow-hidden">
      {/* Editor Header */}
      <div className="bg-gray-50 dark:bg-gray-700 px-4 py-3 border-b border-gray-200 dark:border-gray-600">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-4">
            <h3 className="font-semibold text-gray-900 dark:text-white">
              {problem ? `${problem.title} - Code Editor` : 'Code Editor'}
            </h3>
            <div className="flex items-center space-x-1">
              <div className={`w-2 h-2 rounded-full ${
                connectionStatus === 'connected' ? 'bg-green-400' : 
                connectionStatus === 'connecting' ? 'bg-yellow-400' : 'bg-red-400'
              }`}></div>
              <span className="text-xs text-gray-500 dark:text-gray-400 capitalize">
                {connectionStatus}
              </span>
            </div>
          </div>
          
          <div className="flex items-center space-x-2">
            <select
              value={language}
              onChange={(e) => setLanguage(e.target.value)}
              className="bg-white dark:bg-gray-600 border border-gray-300 dark:border-gray-500 rounded px-3 py-1 text-sm focus:ring-2 focus:ring-blue-500"
            >
              <option value="python">Python</option>
              <option value="javascript">JavaScript</option>
              <option value="java">Java</option>
              <option value="cpp">C++</option>
            </select>
          </div>
        </div>
      </div>

      {/* Real-time Suggestions Bar */}
      {realTimeSuggestions.length > 0 && (
        <div className="bg-blue-50 dark:bg-blue-900/20 px-4 py-2 border-b border-blue-200 dark:border-blue-800">
          <div className="flex items-center space-x-2">
            <Zap className="w-4 h-4 text-blue-600" />
            <span className="text-sm text-blue-700 dark:text-blue-300">
              AI Suggestion: {realTimeSuggestions[0]}
            </span>
          </div>
        </div>
      )}

      {/* Monaco Editor */}
      <div className="h-96">
        <Editor
          height="100%"
          language={language === 'cpp' ? 'cpp' : language}
          value={code}
          onChange={(value) => setCode(value || '')}
          theme="vs-dark"
          options={{
            minimap: { enabled: false },
            scrollBeyondLastLine: false,
            fontSize: 14,
            lineNumbers: 'on',
            roundedSelection: false,
            scrollbar: { verticalScrollbarSize: 10 },
            automaticLayout: true,
            tabSize: 2,
            insertSpaces: true,
            wordWrap: 'on',
            folding: true,
            renderLineHighlight: 'all',
            cursorBlinking: 'smooth'
          }}
        />
      </div>

      {/* Editor Actions */}
      <div className="bg-gray-50 dark:bg-gray-700 px-4 py-3 border-t border-gray-200 dark:border-gray-600">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-2">
            <button
              onClick={handleRunCode}
              disabled={isAnalyzing}
              className="bg-green-600 hover:bg-green-700 disabled:bg-green-400 text-white px-4 py-2 rounded-lg font-medium flex items-center space-x-2 transition-colors"
            >
              <Play className="w-4 h-4" />
              <span>{isAnalyzing ? 'Analyzing...' : 'Run & Analyze'}</span>
            </button>
            
            <button
              onClick={handleSaveCode}
              className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-lg font-medium flex items-center space-x-2 transition-colors"
            >
              <Save className="w-4 h-4" />
              <span>Save</span>
            </button>
          </div>

          <div className="flex items-center space-x-2">
            <button
              onClick={handleResetCode}
              className="bg-gray-600 hover:bg-gray-700 text-white px-3 py-2 rounded-lg flex items-center space-x-1 transition-colors"
            >
              <RotateCcw className="w-4 h-4" />
              <span>Reset</span>
            </button>
            
            <button className="bg-gray-600 hover:bg-gray-700 text-white px-3 py-2 rounded-lg flex items-center space-x-1 transition-colors">
              <Settings className="w-4 h-4" />
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}
EOF

# Create FeedbackPanel component
cat > editor/FeedbackPanel.tsx << 'EOF'
'use client'

import { useState, useEffect } from 'react'
import { AlertCircle, CheckCircle, Info, TrendingUp, Book, ExternalLink, Clock, Zap } from 'lucide-react'
import { useCodeAnalysis } from '@/hooks/useCodeAnalysis'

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

export function FeedbackPanel() {
  const [activeTab, setActiveTab] = useState<'suggestions' | 'analysis' | 'resources'>('suggestions')
  const { suggestions, explanation, isLoading } = useCodeAnalysis()

  const getSeverityIcon = (severity: string) => {
    switch (severity) {
      case 'critical': return <AlertCircle className="w-4 h-4 text-red-500" />
      case 'high': return <AlertCircle className="w-4 h-4 text-orange-500" />
      case 'medium': return <Info className="w-4 h-4 text-yellow-500" />
      case 'low': return <CheckCircle className="w-4 h-4 text-green-500" />
      default: return <Info className="w-4 h-4 text-blue-500" />
    }
  }

  const getTypeColor = (type: string) => {
    switch (type) {
      case 'complexity': return 'bg-purple-100 text-purple-800 dark:bg-purple-900/20 dark:text-purple-300'
      case 'style': return 'bg-blue-100 text-blue-800 dark:bg-blue-900/20 dark:text-blue-300'
      case 'logic': return 'bg-red-100 text-red-800 dark:bg-red-900/20 dark:text-red-300'
      case 'optimization': return 'bg-green-100 text-green-800 dark:bg-green-900/20 dark:text-green-300'
      default: return 'bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300'
    }
  }

  if (isLoading) {
    return (
      <div className="bg-white dark:bg-gray-800 rounded-xl shadow-lg p-6">
        <div className="animate-pulse">
          <div className="h-4 bg-gray-200 dark:bg-gray-700 rounded w-1/4 mb-4"></div>
          <div className="space-y-3">
            <div className="h-4 bg-gray-200 dark:bg-gray-700 rounded"></div>
            <div className="h-4 bg-gray-200 dark:bg-gray-700 rounded w-5/6"></div>
            <div className="h-4 bg-gray-200 dark:bg-gray-700 rounded w-4/6"></div>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-lg overflow-hidden">
      {/* Tab Navigation */}
      <div className="bg-gray-50 dark:bg-gray-700 px-4 py-3 border-b border-gray-200 dark:border-gray-600">
        <div className="flex space-x-4">
          <button
            onClick={() => setActiveTab('suggestions')}
            className={`px-3 py-2 rounded-lg font-medium text-sm transition-colors ${
              activeTab === 'suggestions'
                ? 'bg-blue-600 text-white'
                : 'text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-600'
            }`}
          >
            <div className="flex items-center space-x-2">
              <Zap className="w-4 h-4" />
              <span>Suggestions</span>
              {suggestions.length > 0 && (
                <span className="bg-blue-500 text-white text-xs rounded-full px-2 py-0.5">
                  {suggestions.length}
                </span>
              )}
            </div>
          </button>
          
          <button
            onClick={() => setActiveTab('analysis')}
            className={`px-3 py-2 rounded-lg font-medium text-sm transition-colors ${
              activeTab === 'analysis'
                ? 'bg-blue-600 text-white'
                : 'text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-600'
            }`}
          >
            <div className="flex items-center space-x-2">
              <TrendingUp className="w-4 h-4" />
              <span>Analysis</span>
            </div>
          </button>
          
          <button
            onClick={() => setActiveTab('resources')}
            className={`px-3 py-2 rounded-lg font-medium text-sm transition-colors ${
              activeTab === 'resources'
                ? 'bg-blue-600 text-white'
                : 'text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-600'
            }`}
          >
            <div className="flex items-center space-x-2">
              <Book className="w-4 h-4" />
              <span>Resources</span>
            </div>
          </button>
        </div>
      </div>

      {/* Content */}
      <div className="p-6 max-h-96 overflow-y-auto">
        {activeTab === 'suggestions' && (
          <div className="space-y-4">
            {suggestions.length === 0 ? (
              <div className="text-center py-8">
                <Zap className="w-12 h-12 text-gray-400 mx-auto mb-3" />
                <p className="text-gray-500 dark:text-gray-400">
                  Run your code to get AI-powered suggestions
                </p>
              </div>
            ) : (
              suggestions.map((suggestion, index) => (
                <div
                  key={index}
                  className="border border-gray-200 dark:border-gray-600 rounded-lg p-4 hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors"
                >
                  <div className="flex items-start justify-between mb-2">
                    <div className="flex items-center space-x-2">
                      {getSeverityIcon(suggestion.severity)}
                      <h4 className="font-medium text-gray-900 dark:text-white">
                        {suggestion.title}
                      </h4>
                    </div>
                    <div className="flex items-center space-x-2">
                      <span className={`px-2 py-1 rounded-full text-xs font-medium ${getTypeColor(suggestion.type)}`}>
                        {suggestion.type}
                      </span>
                      {suggestion.line_number && (
                        <span className="text-xs text-gray-500 dark:text-gray-400 bg-gray-100 dark:bg-gray-600 px-2 py-1 rounded">
                          Line {suggestion.line_number}
                        </span>
                      )}
                    </div>
                  </div>
                  <p className="text-gray-600 dark:text-gray-300 mb-3">
                    {suggestion.detail}
                  </p>
                  {suggestion.code_edit && (
                    <div className="bg-gray-100 dark:bg-gray-600 rounded-lg p-3 mt-2">
                      <p className="text-sm text-gray-700 dark:text-gray-300 font-mono">
                        {suggestion.code_edit}
                      </p>
                    </div>
                  )}
                </div>
              ))
            )}
          </div>
        )}

        {activeTab === 'analysis' && (
          <div className="space-y-6">
            {!explanation ? (
              <div className="text-center py-8">
                <TrendingUp className="w-12 h-12 text-gray-400 mx-auto mb-3" />
                <p className="text-gray-500 dark:text-gray-400">
                  Run your code to get detailed analysis
                </p>
              </div>
            ) : (
              <>
                {/* Summary */}
                <div>
                  <h3 className="font-semibold text-gray-900 dark:text-white mb-3 flex items-center">
                    <Info className="w-5 h-5 mr-2 text-blue-500" />
                    Summary
                  </h3>
                  <p className="text-gray-600 dark:text-gray-300 bg-blue-50 dark:bg-blue-900/20 p-4 rounded-lg">
                    {explanation.summary}
                  </p>
                  {explanation.confidence_score && (
                    <div className="mt-2 flex items-center">
                      <span className="text-sm text-gray-500 dark:text-gray-400 mr-2">
                        Confidence Score:
                      </span>
                      <div className="bg-gray-200 dark:bg-gray-600 rounded-full h-2 w-24">
                        <div
                          className="bg-green-500 h-2 rounded-full"
                          style={{ width: `${(explanation.confidence_score || 0) * 100}%` }}
                        ></div>
                      </div>
                      <span className="text-sm text-gray-600 dark:text-gray-300 ml-2">
                        {Math.round((explanation.confidence_score || 0) * 100)}%
                      </span>
                    </div>
                  )}
                </div>

                {/* Complexity Analysis */}
                <div>
                  <h3 className="font-semibold text-gray-900 dark:text-white mb-3 flex items-center">
                    <Clock className="w-5 h-5 mr-2 text-purple-500" />
                    Complexity Analysis
                  </h3>
                  <div className="grid grid-cols-2 gap-4">
                    <div className="bg-purple-50 dark:bg-purple-900/20 p-4 rounded-lg">
                      <p className="text-sm text-gray-600 dark:text-gray-400">Time Complexity</p>
                      <p className="text-lg font-semibold text-purple-700 dark:text-purple-300">
                        {explanation.complexity.time}
                      </p>
                    </div>
                    <div className="bg-green-50 dark:bg-green-900/20 p-4 rounded-lg">
                      <p className="text-sm text-gray-600 dark:text-gray-400">Space Complexity</p>
                      <p className="text-lg font-semibold text-green-700 dark:text-green-300">
                        {explanation.complexity.space}
                      </p>
                    </div>
                  </div>
                </div>

                {/* Issues */}
                {explanation.issues.length > 0 && (
                  <div>
                    <h3 className="font-semibold text-gray-900 dark:text-white mb-3 flex items-center">
                      <AlertCircle className="w-5 h-5 mr-2 text-red-500" />
                      Issues Found
                    </h3>
                    <ul className="space-y-2">
                      {explanation.issues.map((issue, index) => (
                        <li key={index} className="flex items-start space-x-2">
                          <div className="w-2 h-2 bg-red-500 rounded-full mt-2 flex-shrink-0"></div>
                          <span className="text-gray-600 dark:text-gray-300">{issue}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}

                {/* Improvements */}
                {explanation.improvements.length > 0 && (
                  <div>
                    <h3 className="font-semibold text-gray-900 dark:text-white mb-3 flex items-center">
                      <CheckCircle className="w-5 h-5 mr-2 text-green-500" />
                      Suggested Improvements
                    </h3>
                    <ul className="space-y-2">
                      {explanation.improvements.map((improvement, index) => (
                        <li key={index} className="flex items-start space-x-2">
                          <div className="w-2 h-2 bg-green-500 rounded-full mt-2 flex-shrink-0"></div>
                          <span className="text-gray-600 dark:text-gray-300">{improvement}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}

                {/* Next Steps */}
                {explanation.next_steps.length > 0 && (
                  <div>
                    <h3 className="font-semibold text-gray-900 dark:text-white mb-3 flex items-center">
                      <TrendingUp className="w-5 h-5 mr-2 text-blue-500" />
                      Next Steps
                    </h3>
                    <ul className="space-y-2">
                      {explanation.next_steps.map((step, index) => (
                        <li key={index} className="flex items-start space-x-2">
                          <div className="w-2 h-2 bg-blue-500 rounded-full mt-2 flex-shrink-0"></div>
                          <span className="text-gray-600 dark:text-gray-300">{step}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}
              </>
            )}
          </div>
        )}

        {activeTab === 'resources' && (
          <div className="space-y-4">
            {!explanation?.resources || explanation.resources.length === 0 ? (
              <div className="text-center py-8">
                <Book className="w-12 h-12 text-gray-400 mx-auto mb-3" />
                <p className="text-gray-500 dark:text-gray-400">
                  Curated learning resources will appear here after code analysis
                </p>
              </div>
            ) : (
              <>
                <h3 className="font-semibold text-gray-900 dark:text-white mb-4">
                  Recommended Learning Resources
                </h3>
                <div className="grid gap-4">
                  {explanation.resources.map((resource, index) => (
                    <a
                      key={index}
                      href={resource.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="border border-gray-200 dark:border-gray-600 rounded-lg p-4 hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors group"
                    >
                      <div className="flex items-center justify-between">
                        <div className="flex items-center space-x-3">
                          <Book className="w-5 h-5 text-blue-500" />
                          <div>
                            <h4 className="font-medium text-gray-900 dark:text-white group-hover:text-blue-600 dark:group-hover:text-blue-400">
                              {resource.title}
                            </h4>
                            <p className="text-sm text-gray-500 dark:text-gray-400">
                              {resource.url.replace('https://', '')}
                            </p>
                          </div>
                        </div>
                        <ExternalLink className="w-4 h-4 text-gray-400 group-hover:text-blue-500" />
                      </div>
                    </a>
                  ))}
                </div>
              </>
            )}
          </div>
        )}
      </div>
    </div>
  )
}
EOF

# Create ProblemSelector component
cat > editor/ProblemSelector.tsx << 'EOF'
'use client'

import { useState, useEffect } from 'react'
import { Search, Filter, Star, Clock, Users, Code2 } from 'lucide-react'

interface Problem {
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

interface ProblemSelectorProps {
  onSelectProblem: (problem: Problem) => void
  selectedProblem: Problem | null
}

// Sample problems data
const sampleProblems: Problem[] = [
  {
    id: '1',
    title: 'Two Sum',
    description: 'Given an array of integers nums and an integer target, return indices of the two numbers such that they add up to target.',
    difficulty: 'Easy',
    tags: ['Array', 'Hash Table'],
    examples: [
      {
        input: 'nums = [2,7,11,15], target = 9',
        output: '[0,1]',
        explanation: 'Because nums[0] + nums[1] == 9, we return [0, 1].'
      }
    ],
    constraints: '2 ≤ nums.length ≤ 10⁴, -10⁹ ≤ nums[i] ≤ 10⁹, -10⁹ ≤ target ≤ 10⁹',
    starterCode: 'def two_sum(nums, target):\n    # Your solution here\n    pass',
    popularity: 95,
    successRate: 87
  },
  {
    id: '2',
    title: 'Reverse Linked List',
    description: 'Given the head of a singly linked list, reverse the list, and return the reversed list.',
    difficulty: 'Easy',
    tags: ['Linked List', 'Recursion'],
    examples: [
      {
        input: 'head = [1,2,3,4,5]',
        output: '[5,4,3,2,1]'
      }
    ],
    starterCode: '# Definition for singly-linked list.\nclass ListNode:\n    def __init__(self, val=0, next=None):\n        self.val = val\n        self.next = next\n\ndef reverse_list(head):\n    # Your solution here\n    pass',
    popularity: 89,
    successRate: 78
  },
  {
    id: '3',
    title: 'Valid Parentheses',
    description: 'Given a string s containing just the characters \'(\', \')\', \'{\', \'}\', \'[\' and \']\', determine if the input string is valid.',
    difficulty: 'Easy',
    tags: ['String', 'Stack'],
    examples: [
      {
        input: 's = "()"',
        output: 'true'
      },
      {
        input: 's = "()[]{}"',
        output: 'true'
      },
      {
        input: 's = "(]"',
        output: 'false'
      }
    ],
    starterCode: 'def is_valid(s):\n    # Your solution here\n    pass',
    popularity: 92,
    successRate: 82
  },
  {
    id: '4',
    title: 'Maximum Subarray',
    description: 'Given an integer array nums, find the contiguous subarray (containing at least one number) which has the largest sum and return its sum.',
    difficulty: 'Medium',
    tags: ['Array', 'Dynamic Programming'],
    examples: [
      {
        input: 'nums = [-2,1,-3,4,-1,2,1,-5,4]',
        output: '6',
        explanation: '[4,-1,2,1] has the largest sum = 6.'
      }
    ],
    starterCode: 'def max_subarray(nums):\n    # Your solution here\n    pass',
    popularity: 88,
    successRate: 65
  },
  {
    id: '5',
    title: 'Merge Two Sorted Lists',
    description: 'You are given the heads of two sorted linked lists list1 and list2. Merge the two lists in a one sorted list.',
    difficulty: 'Easy',
    tags: ['Linked List', 'Recursion'],
    examples: [
      {
        input: 'list1 = [1,2,4], list2 = [1,3,4]',
        output: '[1,1,2,3,4,4]'
      }
    ],
    starterCode: 'def merge_two_lists(list1, list2):\n    # Your solution here\n    pass',
    popularity: 85,
    successRate: 75
  }
]

export function ProblemSelector({ onSelectProblem, selectedProblem }: ProblemSelectorProps) {
  const [searchTerm, setSearchTerm] = useState('')
  const [selectedDifficulty, setSelectedDifficulty] = useState<string>('All')
  const [selectedTag, setSelectedTag] = useState<string>('All')
  const [filteredProblems, setFilteredProblems] = useState(sampleProblems)

  // Get unique tags
  const allTags = Array.from(new Set(sampleProblems.flatMap(p => p.tags)))

  // Filter problems based on search and filters
  useEffect(() => {
    let filtered = sampleProblems

    if (searchTerm) {
      filtered = filtered.filter(problem =>
        problem.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
        problem.description.toLowerCase().includes(searchTerm.toLowerCase())
      )
    }

    if (selectedDifficulty !== 'All') {
      filtered = filtered.filter(problem => problem.difficulty === selectedDifficulty)
    }

    if (selectedTag !== 'All') {
      filtered = filtered.filter(problem => problem.tags.includes(selectedTag))
    }

    setFilteredProblems(filtered)
  }, [searchTerm, selectedDifficulty, selectedTag])

  const getDifficultyColor = (difficulty: string) => {
    switch (difficulty) {
      case 'Easy': return 'text-green-600 bg-green-50 dark:bg-green-900/20 dark:text-green-400'
      case 'Medium': return 'text-orange-600 bg-orange-50 dark:bg-orange-900/20 dark:text-orange-400'
      case 'Hard': return 'text-red-600 bg-red-50 dark:bg-red-900/20 dark:text-red-400'
      default: return 'text-gray-600 bg-gray-50 dark:bg-gray-700 dark:text-gray-300'
    }
  }

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-lg overflow-hidden">
      {/* Header */}
      <div className="bg-gradient-to-r from-blue-600 to-purple-600 p-6 text-white">
        <h2 className="text-2xl font-bold mb-2">Practice Problems</h2>
        <p className="text-blue-100">Choose a problem to start coding</p>
      </div>

      {/* Search and Filters */}
      <div className="p-4 border-b border-gray-200 dark:border-gray-600 space-y-4">
        {/* Search */}
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-4 h-4" />
          <input
            type="text"
            placeholder="Search problems..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-10 pr-4 py-2 border border-gray-300 dark:border-gray-600 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-white dark:bg-gray-700 text-gray-900 dark:text-white"
          />
        </div>

        {/* Filters */}
        <div className="flex flex-wrap gap-3">
          <select
            value={selectedDifficulty}
            onChange={(e) => setSelectedDifficulty(e.target.value)}
            className="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-gray-900 dark:text-white focus:ring-2 focus:ring-blue-500"
          >
            <option value="All">All Difficulties</option>
            <option value="Easy">Easy</option>
            <option value="Medium">Medium</option>
            <option value="Hard">Hard</option>
          </select>

          <select
            value={selectedTag}
            onChange={(e) => setSelectedTag(e.target.value)}
            className="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-gray-900 dark:text-white focus:ring-2 focus:ring-blue-500"
          >
            <option value="All">All Tags</option>
            {allTags.map(tag => (
              <option key={tag} value={tag}>{tag}</option>
            ))}
          </select>
        </div>
      </div>

      {/* Problems List */}
      <div className="max-h-96 overflow-y-auto">
        {filteredProblems.length === 0 ? (
          <div className="p-8 text-center">
            <Code2 className="w-12 h-12 text-gray-400 mx-auto mb-3" />
            <p className="text-gray-500 dark:text-gray-400">No problems found</p>
          </div>
        ) : (
          <div className="divide-y divide-gray-200 dark:divide-gray-600">
            {filteredProblems.map((problem) => (
              <div
                key={problem.id}
                onClick={() => onSelectProblem(problem)}
                className={`p-4 cursor-pointer transition-all hover:bg-gray-50 dark:hover:bg-gray-700 ${
                  selectedProblem?.id === problem.id ? 'bg-blue-50 dark:bg-blue-900/20 border-l-4 border-blue-500' : ''
                }`}
              >
                <div className="flex items-start justify-between mb-2">
                  <h3 className="font-semibold text-gray-900 dark:text-white group-hover:text-blue-600">
                    {problem.title}
                  </h3>
                  <span className={`px-2 py-1 rounded-full text-xs font-medium ${getDifficultyColor(problem.difficulty)}`}>
                    {problem.difficulty}
                  </span>
                </div>

                <p className="text-gray-600 dark:text-gray-300 text-sm mb-3 line-clamp-2">
                  {problem.description}
                </p>

                {/* Tags */}
                <div className="flex flex-wrap gap-1 mb-3">
                  {problem.tags.map((tag, index) => (
                    <span
                      key={index}
                      className="px-2 py-1 bg-gray-100 dark:bg-gray-600 text-gray-700 dark:text-gray-300 rounded text-xs"
                    >
                      {tag}
                    </span>
                  ))}
                </div>

                {/* Stats */}
                <div className="flex items-center justify-between text-xs text-gray-500 dark:text-gray-400">
                  <div className="flex items-center space-x-4">
                    <div className="flex items-center space-x-1">
                      <Star className="w-3 h-3 fill-yellow-400 text-yellow-400" />
                      <span>{problem.popularity}%</span>
                    </div>
                    <div className="flex items-center space-x-1">
                      <Users className="w-3 h-3" />
                      <span>{problem.successRate}% success</span>
                    </div>
                  </div>
                  {selectedProblem?.id === problem.id && (
                    <span className="text-blue-600 dark:text-blue-400 font-medium">
                      Selected
                    </span>
                  )}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Problem Details */}
      {selectedProblem && (
        <div className="border-t border-gray-200 dark:border-gray-600 p-4 bg-gray-50 dark:bg-gray-700">
          <h4 className="font-semibold text-gray-900 dark:text-white mb-2">Problem Details</h4>
          
          {/* Examples */}
          {selectedProblem.examples.map((example, index) => (
            <div key={index} className="mb-3 text-sm">
              <div className="font-medium text-gray-700 dark:text-gray-300">Example {index + 1}:</div>
              <div className="bg-white dark:bg-gray-800 rounded p-2 mt-1 font-mono text-xs">
                <div><strong>Input:</strong> {example.input}</div>
                <div><strong>Output:</strong> {example.output}</div>
                {example.explanation && (
                  <div><strong>Explanation:</strong> {example.explanation}</div>
                )}
              </div>
            </div>
          ))}

          {/* Constraints */}
          {selectedProblem.constraints && (
            <div className="text-sm">
              <div className="font-medium text-gray-700 dark:text-gray-300 mb-1">Constraints:</div>
              <div className="text-gray-600 dark:text-gray-400 font-mono text-xs">
                {selectedProblem.constraints}
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  )
}
EOF

# Create Dashboard component (simplified version due to length)
cat > dashboard/Dashboard.tsx << 'EOF'
'use client'

import { useState } from 'react'
import { TrendingUp, Clock, Target, Award, BookOpen, Code2, Zap, Calendar } from 'lucide-react'
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, BarChart, Bar, PieChart, Pie, Cell } from 'recharts'

// Sample data for charts
const achievements = [
  { id: 1, title: 'First Steps', description: 'Solved your first problem', icon: '🎯', earned: true },
  { id: 2, title: 'Speed Demon', description: 'Solved 10 problems in a day', icon: '⚡', earned: true },
  { id: 3, title: 'Consistency King', description: 'Solved problems for 7 days straight', icon: '🔥', earned: false },
  { id: 4, title: 'Array Master', description: 'Solved 20 array problems', icon: '📊', earned: true },
  { id: 5, title: 'Hard Problems', description: 'Solved 5 hard difficulty problems', icon: '💪', earned: false }
]

const progressData = [
  { date: '2024-01-01', problems: 5, accuracy: 60 },
  { date: '2024-01-08', problems: 12, accuracy: 65 },
  { date: '2024-01-15', problems: 18, accuracy: 72 },
  { date: '2024-01-22', problems: 25, accuracy: 78 },
  { date: '2024-01-29', problems: 32, accuracy: 82 },
  { date: '2024-02-05', problems: 45, accuracy: 85 },
  { date: '2024-02-12', problems: 58, accuracy: 88 }
]

const topicData = [
  { topic: 'Arrays', solved: 25, total: 30 },
  { topic: 'Linked Lists', solved: 15, total: 20 },
  { topic: 'Trees', solved: 12, total: 25 },
  { topic: 'Dynamic Programming', solved: 8, total: 30 },
  { topic: 'Graphs', solved: 6, total: 20 },
  { topic: 'Sorting', solved: 18, total: 20 }
]

const difficultyData = [
  { name: 'Easy', value: 45, color: '#10B981' },
  { name: 'Medium', value: 32, color: '#F59E0B' },
  { name: 'Hard', value: 15, color: '#EF4444' }
]

const recentActivity = [
  { problem: 'Two Sum', difficulty: 'Easy', status: 'Solved', time: '2 hours ago', score: 95 },
  { problem: 'Reverse Linked List', difficulty: 'Easy', status: 'Solved', time: '1 day ago', score: 88 },
  { problem: 'Valid Parentheses', difficulty: 'Easy', status: 'Attempted', time: '2 days ago', score: 65 },
  { problem: 'Maximum Subarray', difficulty: 'Medium', status: 'Solved', time: '3 days ago', score: 92 },
  { problem: 'Merge Intervals', difficulty: 'Medium', status: 'Attempted', time: '4 days ago', score: 70 }
]

export function Dashboard() {
  const [activeTab, setActiveTab] = useState<'overview' | 'progress' | 'achievements'>('overview')

  const stats = {
    totalSolved: 92,
    weekStreak: 12,
    averageScore: 87,
    totalTime: 145 // hours
  }

  const getDifficultyColor = (difficulty: string) => {
    switch (difficulty) {
      case 'Easy': return 'text-green-600 bg-green-50 dark:bg-green-900/20 dark:text-green-400'
      case 'Medium': return 'text-orange-600 bg-orange-50 dark:bg-orange-900/20 dark:text-orange-400'
      case 'Hard': return 'text-red-600 bg-red-50 dark:bg-red-900/20 dark:text-red-400'
      default: return 'text-gray-600 bg-gray-50 dark:bg-gray-700 dark:text-gray-300'
    }
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="bg-gradient-to-r from-purple-600 to-blue-600 rounded-xl p-6 text-white">
        <h1 className="text-3xl font-bold mb-2">Your Coding Journey</h1>
        <p className="text-purple-100">Track your progress and achieve your goals</p>
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-500 dark:text-gray-400 text-sm">Problems Solved</p>
              <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.totalSolved}</p>
            </div>
            <div className="bg-green-100 dark:bg-green-900/20 p-3 rounded-lg">
              <Code2 className="w-6 h-6 text-green-600" />
            </div>
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-500 dark:text-gray-400 text-sm">Day Streak</p>
              <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.weekStreak}</p>
            </div>
            <div className="bg-orange-100 dark:bg-orange-900/20 p-3 rounded-lg">
              <Calendar className="w-6 h-6 text-orange-600" />
            </div>
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-500 dark:text-gray-400 text-sm">Average Score</p>
              <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.averageScore}%</p>
            </div>
            <div className="bg-blue-100 dark:bg-blue-900/20 p-3 rounded-lg">
              <Target className="w-6 h-6 text-blue-600" />
            </div>
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-500 dark:text-gray-400 text-sm">Total Hours</p>
              <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.totalTime}h</p>
            </div>
            <div className="bg-purple-100 dark:bg-purple-900/20 p-3 rounded-lg">
              <Clock className="w-6 h-6 text-purple-600" />
            </div>
          </div>
        </div>
      </div>

      {/* Tab Navigation */}
      <div className="bg-white dark:bg-gray-800 rounded-xl shadow-lg overflow-hidden">
        <div className="border-b border-gray-200 dark:border-gray-600">
          <nav className="flex space-x-8 px-6">
            <button
              onClick={() => setActiveTab('overview')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'overview'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center space-x-2">
                <TrendingUp className="w-4 h-4" />
                <span>Overview</span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('progress')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'progress'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center space-x-2">
                <BookOpen className="w-4 h-4" />
                <span>Progress</span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('achievements')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'achievements'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center space-x-2">
                <Award className="w-4 h-4" />
                <span>Achievements</span>
              </div>
            </button>
          </nav>
        </div>

        <div className="p-6">
          {activeTab === 'overview' && (
            <div className="space-y-6">
              {/* Progress Chart */}
              <div>
                <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
                  Weekly Progress
                </h3>
                <div className="h-64">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={progressData}>
                      <CartesianGrid strokeDasharray="3 3" className="opacity-30" />
                      <XAxis 
                        dataKey="date" 
                        tickFormatter={(date) => new Date(date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}
                      />
                      <YAxis />
                      <Tooltip 
                        labelFormatter={(date) => new Date(date).toLocaleDateString()}
                        formatter={(value, name) => [
                          name === 'problems' ? `${value} problems` : `${value}%`,
                          name === 'problems' ? 'Problems Solved' : 'Accuracy'
                        ]}
                      />
                      <Line type="monotone" dataKey="problems" stroke="#3B82F6" strokeWidth={2} />
                      <Line type="monotone" dataKey="accuracy" stroke="#10B981" strokeWidth={2} />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
              </div>

              {/* Recent Activity */}
              <div>
                <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
                  Recent Activity
                </h3>
                <div className="space-y-3">
                  {recentActivity.map((activity, index) => (
                    <div key={index} className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
                      <div className="flex items-center space-x-3">
                        <div className={`w-2 h-2 rounded-full ${
                          activity.status === 'Solved' ? 'bg-green-500' : 'bg-yellow-500'
                        }`}></div>
                        <div>
                          <p className="font-medium text-gray-900 dark:text-white">
                            {activity.problem}
                          </p>
                          <p className="text-sm text-gray-500 dark:text-gray-400">
                            {activity.time}
                          </p>
                        </div>
                      </div>
                      <div className="flex items-center space-x-3">
                        <span className={`px-2 py-1 rounded-full text-xs font-medium ${getDifficultyColor(activity.difficulty)}`}>
                          {activity.difficulty}
                        </span>
                        <span className="text-sm font-medium text-gray-600 dark:text-gray-300">
                          {activity.score}%
                        </span>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}

          {activeTab === 'achievements' && (
            <div className="space-y-6">
              <div>
                <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
                  Your Achievements
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                  {achievements.map((achievement) => (
                    <div
                      key={achievement.id}
                      className={`p-4 rounded-lg border-2 ${
                        achievement.earned
                          ? 'border-green-200 bg-green-50 dark:border-green-700 dark:bg-green-900/20'
                          : 'border-gray-200 bg-gray-50 dark:border-gray-600 dark:bg-gray-700'
                      }`}
                    >
                      <div className="text-center">
                        <div className="text-3xl mb-2">{achievement.icon}</div>
                        <h4 className={`font-semibold mb-1 ${
                          achievement.earned
                            ? 'text-green-800 dark:text-green-200'
                            : 'text-gray-600 dark:text-gray-400'
                        }`}>
                          {achievement.title}
                        </h4>
                        <p className={`text-sm ${
                          achievement.earned
                            ? 'text-green-600 dark:text-green-300'
                            : 'text-gray-500 dark:text-gray-400'
                        }`}>
                          {achievement.description}
                        </p>
                        {achievement.earned && (
                          <div className="mt-2">
                            <span className="bg-green-100 text-green-800 dark:bg-green-800 dark:text-green-100 px-2 py-1 rounded-full text-xs font-medium">
                              Earned ✓
                            </span>
                          </div>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
EOF

echo "✅ Main component files created successfully!"
echo ""
echo "📁 Created components:"
echo "├── layout/Navbar.tsx"
echo "├── editor/CodeEditor.tsx"
echo "├── editor/FeedbackPanel.tsx"
echo "├── editor/ProblemSelector.tsx"
echo "└── dashboard/Dashboard.tsx"
echo ""
echo "🎉 All frontend components are now ready!"
echo ""
echo "📝 Next steps:"
echo "1. cd ai-coding-coach"
echo "2. ./scripts/setup.sh (installs dependencies)"
echo "3. Add your API keys to backend/.env"
echo "4. ./scripts/dev.sh (starts both servers)"
echo "5. Open http://localhost:3000"