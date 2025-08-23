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
    localStorage.setItem(`code_${problem?.id || 'draft'}`, JSON.stringify(savedCode))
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