# AI Coding Coach Frontend

A modern, responsive frontend for the AI-Powered Coding Coach platform built with Next.js, TypeScript, and Tailwind CSS.

## Features

- 🎯 **Interactive Code Editor** with Monaco Editor
- 🤖 **Real-time AI Suggestions** via WebSocket connection
- 📊 **Comprehensive Analytics Dashboard** with progress tracking
- 🔄 **Live Feedback System** with detailed code analysis
- 🎨 **Modern UI/UX** with dark mode support
- 📱 **Fully Responsive** design for all devices
- ⚡ **Real-time Updates** through WebSocket integration

## Tech Stack

- **Framework**: Next.js 14 with App Router
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Code Editor**: Monaco Editor (VS Code editor)
- **Charts**: Recharts
- **Icons**: Lucide React
- **WebSocket**: Native WebSocket API
- **State Management**: React Hooks

## Getting Started

### Prerequisites

- Node.js 18+ and npm
- Your backend server running on `http://localhost:8000`

### Installation

1. **Clone and setup the project**:
```bash
# Create the Next.js project
npx create-next-app@latest ai-coding-coach-frontend --typescript --tailwind --eslint --app

# Navigate to the project
cd ai-coding-coach-frontend
```

2. **Install dependencies**:
```bash
npm install @monaco-editor/react lucide-react @headlessui/react framer-motion axios ws @types/ws react-hot-toast recharts @radix-ui/react-tabs @radix-ui/react-dialog @radix-ui/react-progress @radix-ui/react-select class-variance-authority clsx tailwind-merge
```

3. **Set up environment variables**:
```bash
cp .env.example .env.local
# Edit .env.local with your backend URL
```

4. **Start the development server**:
```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser.

## Project Structure

```
src/
├── app/                    # Next.js App Router
│   ├── globals.css        # Global styles
│   ├── layout.tsx         # Root layout
│   └── page.tsx           # Home page
├── components/            # React components
│   ├── dashboard/         # Dashboard components
│   ├── editor/           # Code editor components
│   ├── layout/           # Layout components
│   └── ui/               # Reusable UI components
├── hooks/                # Custom React hooks
├── services/             # API services
├── types/                # TypeScript type definitions
└── lib/                  # Utility functions
```

## Key Components

### Code Editor (`components/editor/CodeEditor.tsx`)
- Monaco Editor integration
- Real-time WebSocket communication
- Multi-language support (Python, JavaScript, Java, C++)
- Code saving and reset functionality

### Feedback Panel (`components/editor/FeedbackPanel.tsx`)
- AI-powered suggestions display
- Detailed code analysis results
- Learning resources recommendations
- Tabbed interface for different feedback types

### Problem Selector (`components/editor/ProblemSelector.tsx`)
- Searchable problem library
- Filter by difficulty and tags
- Problem details and examples
- Interactive problem selection

### Dashboard (`components/dashboard/Dashboard.tsx`)
- Progress tracking charts
- Achievement system
- Topic-wise progress analysis
- Recent activity feed

## API Integration

### WebSocket Connection (`hooks/useWebSocket.ts`)
- Real-time communication with backend
- Automatic reconnection handling
- Message queuing and error handling

### Code Analysis (`hooks/useCodeAnalysis.ts`)
- Full code analysis requests
- Suggestion-only requests
- Explanation-only requests
- State management for analysis results

### API Service (`services/apiService.ts`)
- RESTful API client
- Error handling and retry logic
- Type-safe request/response handling

## WebSocket Events

The frontend communicates with your backend through these WebSocket message types:

```typescript
// Client to Server
{
  type: 'code_change',
  data: { code: string, language: string, timestamp: number }
}

{
  type: 'session_start',
  client_id: string,
  timestamp: number
}

// Server to Client
{
  type: 'analysis_update',
  client_id: string,
  timestamp: number,
  analysis: string
}

{
  type: 'session_started',
  client_id: string,
  message: string
}
```

## Backend Integration

The frontend is designed to work seamlessly with your FastAPI backend:

- **API Endpoints**: `/api/v1/analyze`, `/api/v1/suggest`, `/api/v1/explain`
- **WebSocket**: `/ws/{client_id}`
- **Health Check**: `/health`

Ensure your backend CORS settings allow the frontend origin:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

## Customization

### Themes
The app supports light/dark mode switching. Customize colors in `globals.css` and Tailwind configuration.

### Problem Library
Add more problems by modifying the `sampleProblems` array in `ProblemSelector.tsx`.

### Charts and Analytics
Customize dashboard charts by modifying the data structures in `Dashboard.tsx`.

## Building for Production

```bash
# Build the application
npm run build

# Start production server
npm start
```

## Development Tips

1. **Hot Reload**: The Monaco Editor and WebSocket connections are preserved during hot reloads
2. **Error Boundaries**: Add error boundaries for better error handling in production
3. **Performance**: Use React DevTools to monitor component re-renders
4. **Accessibility**: The app follows WCAG guidelines for accessibility

## Troubleshooting

### WebSocket Connection Issues
- Ensure backend is running on the correct port
- Check CORS configuration in your backend
- Verify WebSocket URL in environment variables

### Monaco Editor Loading
- Editor lazy loads; show loading state while initializing
- Check console for any Monaco-related errors

### API Request Failures
- Verify backend health at `/health` endpoint
- Check network tab for request/response details
- Ensure proper error handling in API service

## Contributing

1. Follow the existing code style and patterns
2. Add TypeScript types for new features
3. Include error handling for user-facing features
4. Test WebSocket connections thoroughly
5. Ensure responsive design works on all screen sizes

## License

This project is part of the AI Coding Coach platform and follows the same licensing terms.