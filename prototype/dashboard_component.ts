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

              {/* Topic Progress & Difficulty Distribution */}
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                <div>
                  <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
                    Topic Progress
                  </h3>
                  <div className="space-y-3">
                    {topicData.map((topic, index) => (
                      <div key={index} className="flex items-center justify-between">
                        <span className="text-sm text-gray-600 dark:text-gray-300 w-32">
                          {topic.topic}
                        </span>
                        <div className="flex-1 mx-4">
                          <div className="bg-gray-200 dark:bg-gray-600 rounded-full h-2">
                            <div
                              className="bg-blue-500 h-2 rounded-full"
                              style={{ width: `${(topic.solved / topic.total) * 100}%` }}
                            ></div>
                          </div>
                        </div>
                        <span className="text-sm text-gray-500 dark:text-gray-400">
                          {topic.solved}/{topic.total}
                        </span>
                      </div>
                    ))}
                  </div>
                </div>

                <div>
                  <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
                    Difficulty Distribution
                  </h3>
                  <div className="h-48">
                    <ResponsiveContainer width="100%" height="100%">
                      <PieChart>
                        <Pie
                          data={difficultyData}
                          cx="50%"
                          cy="50%"
                          outerRadius={60}
                          dataKey="value"
                        >
                          {difficultyData.map((entry, index) => (
                            <Cell key={`cell-${index}`} fill={entry.color} />
                          ))}
                        </Pie>
                        <Tooltip formatter={(value) => [`${value} problems`, 'Count']} />
                      </PieChart>
                    </ResponsiveContainer>
                  </div>
                  <div className="flex justify-center space-x-4 mt-2">
                    {difficultyData.map((entry, index) => (
                      <div key={index} className="flex items-center space-x-1">
                        <div
                          className="w-3 h-3 rounded-full"
                          style={{ backgroundColor: entry.color }}
                        ></div>
                        <span className="text-sm text-gray-600 dark:text-gray-300">
                          {entry.name} ({entry.value})
                        </span>
                      </div>
                    ))}
                  </div>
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

          {activeTab === 'progress' && (
            <div className="space-y-6">
              <div>
                <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
                  Detailed Progress Analysis
                </h3>
                
                {/* Topic Breakdown Bar Chart */}
                <div className="h-64 mb-6">
                  <ResponsiveContainer width="100%" height="100%">
                    <BarChart data={topicData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="topic" />
                      <YAxis />
                      <Tooltip />
                      <Bar dataKey="solved" fill="#3B82F6" name="Solved" />
                      <Bar dataKey="total" fill="#E5E7EB" name="Total" />
                    </BarChart>
                  </ResponsiveContainer>
                </div>

                {/* Learning Path Recommendations */}
                <div className="bg-blue-50 dark:bg-blue-900/20 rounded-lg p-6">
                  <h4 className="font-semibold text-blue-900 dark:text-blue-100 mb-3">
                    <Zap className="w-5 h-5 inline mr-2" />
                    AI-Recommended Next Steps
                  </h4>
                  <ul className="space-y-2 text-blue-800 dark:text-blue-200">
                    <li>• Focus on Dynamic Programming - you're at 27% completion</li>
                    <li>• Practice more Hard difficulty problems to improve your score</li>
                    <li>• Review Tree algorithms - recent attempts show room for improvement</li>
                    <li>• Consider mock interview sessions for real-world practice</li>
                  </ul>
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

              {/* Progress towards next achievements */}
              <div className="bg-gray-50 dark:bg-gray-700 rounded-lg p-6">
                <h4 className="font-semibold text-gray-900 dark:text-white mb-4">
                  Progress Towards Next Achievements
                </h4>
                <div className="space-y-4">
                  <div>
                    <div className="flex justify-between items-center mb-2">
                      <span className="text-sm text-gray-600 dark:text-gray-300">
                        🔥 Consistency King (5/7 days)
                      </span>
                      <span className="text-sm text-gray-500">71%</span>
                    </div>
                    <div className="bg-gray-200 dark:bg-gray-600 rounded-full h-2">
                      <div className="bg-orange-500 h-2 rounded-full" style={{ width: '71%' }}></div>
                    </div>
                  </div>
                  <div>
                    <div className="flex justify-between items-center mb-2">
                      <span className="text-sm text-gray-600 dark:text-gray-300">
                        💪 Hard Problems (2/5 solved)
                      </span>
                      <span className="text-sm text-gray-500">40%</span>
                    </div>
                    <div className="bg-gray-200 dark:bg-gray-600 rounded-full h-2">
                      <div className="bg-red-500 h-2 rounded-full" style={{ width: '40%' }}></div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
} progressData = [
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

const