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