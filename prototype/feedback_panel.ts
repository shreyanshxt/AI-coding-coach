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