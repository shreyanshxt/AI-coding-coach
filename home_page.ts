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