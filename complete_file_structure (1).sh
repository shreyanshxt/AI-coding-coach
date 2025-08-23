#!/bin/bash

# AI Coding Coach - Complete Project Setup Script
echo "🚀 Setting up AI Coding Coach project structure..."

# Create root directory
mkdir -p ai-coding-coach
cd ai-coding-coach

# Initialize git
git init
git branch -M main

# Create main directories
mkdir -p frontend backend docs scripts

# Create .gitignore
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
__pycache__/
*.pyc
venv/
env/

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Environment variables
.env
.env.local
.env.production
.env.staging

# Build outputs
.next/
dist/
build/
out/

# Cache
.cache/
*.tsbuildinfo

# Database
*.sqlite
*.db

# Temporary files
*.tmp
*.temp
EOF

# Create main README.md
cat > README.md << 'EOF'
# AI Coding Coach 🤖

An intelligent coding mentor that provides real-time feedback, suggestions, and analysis to help developers improve their programming skills.

## ✨ Features

- 🎯 **Interactive Code Editor** with syntax highlighting
- 🤖 **Real-time AI Suggestions** powered by advanced AI models
- 📊 **Comprehensive Analytics** with progress tracking
- 📱 **Responsive Design** works on all devices
- 🌙 **Dark Mode Support** for comfortable coding
- ⚡ **Real-time Updates** via WebSocket connections

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- Python 3.8+
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/ai-coding-coach.git
   cd ai-coding-coach
   ```

2. **Run the setup script**
   ```bash
   chmod +x scripts/setup.sh
   ./scripts/setup.sh
   ```

3. **Start development servers**
   ```bash
   ./scripts/dev.sh
   ```

4. **Open your browser**
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:8000/docs

## 🏗️ Architecture

- **Frontend**: Next.js 14, TypeScript, Tailwind CSS
- **Backend**: FastAPI, Python, WebSockets
- **Code Editor**: Monaco Editor (VS Code editor)
- **Charts**: Recharts
- **Real-time**: WebSocket connections

## 📖 Documentation

- [API Documentation](docs/API.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Contributing Guidelines](docs/CONTRIBUTING.md)

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
EOF

# Create LICENSE file
cat > LICENSE << 'EOF'
MIT License

Copyright (c) 2025 AI Coding Coach

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF

# Setup Frontend
cd frontend

# Create Next.js project structure
mkdir -p src/app src/components/{ui,editor,dashboard,layout} src/hooks src/services src/types src/lib public

# Frontend package.json
cat > package.json << 'EOF'
{
  "name": "ai-coding-coach-frontend",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint",
    "type-check": "tsc --noEmit"
  },
  "dependencies": {
    "@headlessui/react": "^1.7.17",
    "@monaco-editor/react": "^4.6.0",
    "@radix-ui/react-dialog": "^1.0.5",
    "@radix-ui/react-progress": "^1.0.3",
    "@radix-ui/react-select": "^2.0.0",
    "@radix-ui/react-tabs": "^1.0.4",
    "@types/node": "^20",
    "@types/react": "^18",
    "@types/react-dom": "^18",
    "@types/ws": "^8.5.10",
    "autoprefixer": "^10.0.1",
    "axios": "^1.6.2",
    "class-variance-authority": "^0.7.0",
    "clsx": "^2.0.0",
    "eslint": "^8",
    "eslint-config-next": "14.0.4",
    "framer-motion": "^10.16.16",
    "lucide-react": "^0.294.0",
    "next": "14.0.4",
    "postcss": "^8",
    "react": "^18",
    "react-dom": "^18",
    "react-hot-toast": "^2.4.1",
    "recharts": "^2.8.0",
    "tailwind-merge": "^2.1.0",
    "tailwindcss": "^3.3.0",
    "typescript": "^5",
    "ws": "^8.14.2"
  },
  "devDependencies": {
    "@types/react": "^18.2.45",
    "@types/react-dom": "^18.2.18"
  }
}
EOF

# Next.js config
cat > next.config.js << 'EOF'
/** @type {import('next').NextConfig} */
const nextConfig = {
  experimental: {
    appDir: true,
  },
  webpack: (config) => {
    config.resolve.fallback = {
      ...config.resolve.fallback,
      fs: false,
    };
    return config;
  },
};

module.exports = nextConfig;
EOF

# Tailwind config
cat > tailwind.config.js << 'EOF'
/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: 'class',
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx,mdx}',
    './src/components/**/*.{js,ts,jsx,tsx,mdx}',
    './src/app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      animation: {
        "fade-in": "fadeIn 0.5s ease-in-out",
        "slide-up": "slideUp 0.3s ease-out",
      },
      keyframes: {
        fadeIn: {
          "0%": { opacity: "0" },
          "100%": { opacity: "1" },
        },
        slideUp: {
          "0%": { transform: "translateY(10px)", opacity: "0" },
          "100%": { transform: "translateY(0)", opacity: "1" },
        },
      },
    },
  },
  plugins: [],
};
EOF

# TypeScript config
cat > tsconfig.json << 'EOF'
{
  "compilerOptions": {
    "target": "es5",
    "lib": ["dom", "dom.iterable", "es6"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [
      {
        "name": "next"
      }
    ],
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
EOF

# PostCSS config
cat > postcss.config.js << 'EOF'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
EOF

# Environment example
cat > .env.local.example << 'EOF'
# Backend API URL
NEXT_PUBLIC_API_URL=http://localhost:8000

# WebSocket URL
NEXT_PUBLIC_WS_URL=ws://localhost:8000

# App Configuration
NEXT_PUBLIC_APP_NAME="AI Coding Coach"
NEXT_PUBLIC_APP_VERSION="1.0.0"

# Feature Flags
NEXT_PUBLIC_ENABLE_WEBSOCKET=true
NEXT_PUBLIC_ENABLE_ANALYTICS=false
NEXT_PUBLIC_DEBUG_MODE=true

# Development Settings
NODE_ENV=development
EOF

# Go back to root and setup backend
cd ../backend

# Create backend directory structure
mkdir -p app/{core,models,routes,services} tests

# Create __init__.py files
touch app/__init__.py app/core/__init__.py app/models/__init__.py app/routes/__init__.py app/services/__init__.py

# Backend requirements.txt
cat > requirements.txt << 'EOF'
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
python-multipart==0.0.6
python-dotenv==1.0.0
aiofiles==23.2.1
redis==5.0.1
httpx==0.25.2
websockets==12.0
EOF

# Backend environment example
cat > .env.example << 'EOF'
# API Keys
OPENAI_API_KEY=your_openai_api_key_here
CURSOR_AI_API_KEY=your_cursor_ai_api_key_here

# Database
REDIS_URL=redis://localhost:6379

# Environment
ENVIRONMENT=development
DEBUG=true

# CORS
ALLOWED_ORIGINS=http://localhost:3000,http://127.0.0.1:3000
EOF

# Main FastAPI app
cat > main.py << 'EOF'
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from app.routes import analyze
from app.core.websocket_manager import WebSocketManager
from app.core.logger import logger
import uvicorn
import json

app = FastAPI(
    title="AI Coding Coach",
    description="Intelligent coding mentor with real-time feedback",
    version="1.0.0"
)

# CORS middleware for frontend connection
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000", "*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# WebSocket manager for real-time features
websocket_manager = WebSocketManager()

# Include API routes
app.include_router(analyze.router, prefix="/api/v1")

@app.get("/")
def root():
    return {
        "message": "AI Coding Coach API is running",
        "version": "1.0.0",
        "docs": "/docs",
        "websocket": "/ws/{client_id}"
    }

@app.get("/health")
def health_check():
    return {"status": "healthy", "service": "ai-coding-coach-backend"}

# Enhanced WebSocket endpoint for real-time features
@app.websocket("/ws/{client_id}")
async def websocket_endpoint(websocket: WebSocket, client_id: str):
    await websocket_manager.connect(websocket, client_id)
    logger.info(f"Client {client_id} connected")
    
    try:
        while True:
            data = await websocket.receive_text()
            message_data = json.loads(data)
            
            if message_data.get("type") == "code_change":
                response = {
                    "type": "analysis_update",
                    "client_id": client_id,
                    "timestamp": message_data.get("timestamp"),
                    "analysis": "Real-time analysis placeholder"
                }
                await websocket_manager.send_personal_message(json.dumps(response), websocket)
                
            elif message_data.get("type") == "session_start":
                response = {
                    "type": "session_started",
                    "client_id": client_id,
                    "message": "Coding session started - tracking enabled"
                }
                await websocket_manager.send_personal_message(json.dumps(response), websocket)
                
    except WebSocketDisconnect:
        websocket_manager.disconnect(websocket)
        logger.info(f"Client {client_id} disconnected")

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
EOF

# Go back to root and create scripts
cd ../scripts

# Setup script
cat > setup.sh << 'EOF'
#!/bin/bash

echo "🚀 Setting up AI Coding Coach..."

# Backend setup
echo "📦 Setting up backend..."
cd backend
python -m venv venv

# Activate virtual environment (cross-platform)
if [[ "$OSTYPE" == "msys" ]]; then
    source venv/Scripts/activate
else
    source venv/bin/activate
fi

pip install -r requirements.txt
cp .env.example .env
echo "✅ Backend setup complete"

# Frontend setup
echo "📦 Setting up frontend..."
cd ../frontend
npm install
cp .env.local.example .env.local
echo "✅ Frontend setup complete"

echo ""
echo "🎉 Setup complete!"
echo "📝 Next steps:"
echo "1. Edit backend/.env with your API keys"
echo "2. Edit frontend/.env.local if needed"
echo "3. Run './scripts/dev.sh' to start development servers"
EOF

# Development script
cat > dev.sh << 'EOF'
#!/bin/bash

echo "🚀 Starting AI Coding Coach development servers..."

# Function to cleanup on exit
cleanup() {
    echo "🛑 Stopping development servers..."
    kill $BACKEND_PID $FRONTEND_PID 2>/dev/null
    exit 0
}

trap cleanup INT TERM

# Start backend
echo "🔧 Starting backend server..."
cd backend

# Activate virtual environment (cross-platform)
if [[ "$OSTYPE" == "msys" ]]; then
    source venv/Scripts/activate
else
    source venv/bin/activate
fi

python main.py &
BACKEND_PID=$!

# Start frontend
echo "🎨 Starting frontend server..."
cd ../frontend
npm run dev &
FRONTEND_PID=$!

echo ""
echo "🎉 Development servers started!"
echo "📱 Frontend: http://localhost:3000"
echo "🔧 Backend API: http://localhost:8000"
echo "📖 API Docs: http://localhost:8000/docs"
echo ""
echo "Press Ctrl+C to stop all servers"

# Wait for user interrupt
wait
EOF

# Production build script
cat > build.sh << 'EOF'
#!/bin/bash

echo "🏗️ Building AI Coding Coach for production..."

# Build frontend
echo "📦 Building frontend..."
cd frontend
npm run build
echo "✅ Frontend build complete"

# Backend is ready as-is for production
echo "✅ Backend ready for production"

echo "🎉 Production build complete!"
EOF

# Make scripts executable
chmod +x setup.sh dev.sh build.sh

# Go back to root and create docs
cd ../docs

# API Documentation
cat > API.md << 'EOF'
# API Documentation

## Base URL
- Development: `http://localhost:8000`
- Production: Your deployed backend URL

## Authentication
Currently, no authentication is required for the development version.

## Endpoints

### Health Check
```
GET /health
```
Returns the health status of the API.

**Response:**
```json
{
  "status": "healthy",
  "service": "ai-coding-coach-backend"
}
```

### Code Analysis
```
POST /api/v1/analyze
```
Performs comprehensive code analysis including suggestions and explanations.

**Request Body:**
```json
{
  "code": "def fibonacci(n):\n    if n <= 1:\n        return n\n    return fibonacci(n-1) + fibonacci(n-2)",
  "language": "python",
  "problem_title": "Fibonacci Sequence",
  "problem_description": "Calculate the nth Fibonacci number",
  "constraints": "n >= 0",
  "user_id": "optional_user_id",
  "session_id": "optional_session_id"
}
```

**Response:**
```json
{
  "suggestions": [
    {
      "title": "Optimize recursive approach",
      "detail": "Consider using dynamic programming to avoid redundant calculations",
      "type": "optimization",
      "severity": "high",
      "code_edit": "Use memoization or iterative approach",
      "line_number": 3
    }
  ],
  "explanation": {
    "summary": "Your Python solution implements a recursive Fibonacci calculation",
    "complexity": {
      "time": "O(2^n)",
      "space": "O(n)"
    },
    "issues": ["Exponential time complexity due to repeated calculations"],
    "improvements": ["Implement memoization", "Use iterative approach"],
    "next_steps": ["Learn dynamic programming patterns"],
    "resources": [
      {
        "title": "Dynamic Programming Guide",
        "url": "https://example.com/dp-guide"
      }
    ],
    "confidence_score": 0.95
  },
  "analysis_id": "uuid-here",
  "timestamp": "2025-01-01T12:00:00Z",
  "processing_time": 1.23
}
```

### Quick Suggestions
```
POST /api/v1/suggest
```
Returns only AI suggestions without detailed explanation.

### Detailed Explanation
```
POST /api/v1/explain
```
Returns only detailed code explanation without suggestions.

## WebSocket Connection

### Connect
```
ws://localhost:8000/ws/{client_id}
```

### Message Types

**Client to Server:**
```json
{
  "type": "code_change",
  "data": {
    "code": "your code here",
    "language": "python",
    "timestamp": 1640995200000
  }
}
```

**Server to Client:**
```json
{
  "type": "analysis_update",
  "client_id": "your-client-id",
  "timestamp": 1640995200000,
  "analysis": "Real-time analysis results"
}
```

## Error Handling

All endpoints return appropriate HTTP status codes:
- 200: Success
- 400: Bad Request
- 422: Validation Error
- 500: Internal Server Error

Error response format:
```json
{
  "detail": "Error description"
}
```
EOF

# Deployment Guide
cat > DEPLOYMENT.md << 'EOF'
# Deployment Guide

## Frontend Deployment (Vercel - Recommended)

1. **Push to GitHub**
   ```bash
   git add .
   git commit -m "Initial commit"
   git push origin main
   ```

2. **Deploy to Vercel**
   - Visit [vercel.com](https://vercel.com)
   - Import your GitHub repository
   - Set build settings:
     - Framework: Next.js
     - Root Directory: `frontend`
     - Build Command: `npm run build`
   - Add environment variables:
     - `NEXT_PUBLIC_API_URL`: Your backend URL
     - `NEXT_PUBLIC_WS_URL`: Your WebSocket URL

3. **Custom Domain (Optional)**
   - Add your domain in Vercel dashboard
   - Update DNS settings as instructed

## Backend Deployment Options

### Option 1: Railway (Recommended)

1. **Create Railway Account**
   - Visit [railway.app](https://railway.app)
   - Connect your GitHub account

2. **Deploy Backend**
   - Create new project from GitHub repo
   - Set root directory to `backend`
   - Add environment variables:
     - `OPENAI_API_KEY`
     - `CURSOR_AI_API_KEY`
     - `ENVIRONMENT=production`
     - `DEBUG=false`

3. **Configure Domain**
   - Railway provides a custom domain
   - Update frontend `NEXT_PUBLIC_API_URL`

### Option 2: Heroku

1. **Install Heroku CLI**
   ```bash
   npm install -g heroku
   ```

2. **Create Heroku App**
   ```bash
   heroku create your-app-name
   ```

3. **Add Procfile** (in backend directory)
   ```
   web: uvicorn main:app --host=0.0.0.0 --port=${PORT:-8000}
   ```

4. **Deploy**
   ```bash
   git subtree push --prefix=backend heroku main
   ```

### Option 3: Docker

1. **Create Dockerfiles**

   **Frontend Dockerfile:**
   ```dockerfile
   FROM node:18-alpine
   WORKDIR /app
   COPY package*.json ./
   RUN npm install
   COPY . .
   RUN npm run build
   EXPOSE 3000
   CMD ["npm", "start"]
   ```

   **Backend Dockerfile:**
   ```dockerfile
   FROM python:3.9-slim
   WORKDIR /app
   COPY requirements.txt .
   RUN pip install -r requirements.txt
   COPY . .
   EXPOSE 8000
   CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
   ```

2. **Docker Compose**
   ```yaml
   version: '3.8'
   services:
     frontend:
       build: ./frontend
       ports:
         - "3000:3000"
       environment:
         - NEXT_PUBLIC_API_URL=http://backend:8000
     
     backend:
       build: ./backend
       ports:
         - "8000:8000"
       environment:
         - OPENAI_API_KEY=${OPENAI_API_KEY}
         - CURSOR_AI_API_KEY=${CURSOR_AI_API_KEY}
   ```

## Environment Variables

### Frontend (.env.local)
```env
NEXT_PUBLIC_API_URL=https://your-backend-url.com
NEXT_PUBLIC_WS_URL=wss://your-backend-url.com
NEXT_PUBLIC_APP_NAME="AI Coding Coach"
```

### Backend (.env)
```env
OPENAI_API_KEY=sk-...
CURSOR_AI_API_KEY=your-cursor-key
ENVIRONMENT=production
DEBUG=false
ALLOWED_ORIGINS=https://your-frontend-url.com
```

## Performance Optimization

### Frontend
- Enable Next.js Image Optimization
- Use CDN for static assets
- Implement caching strategies
- Enable compression

### Backend
- Use Redis for caching
- Implement rate limiting
- Add database connection pooling
- Enable GZIP compression

## Monitoring

### Frontend
- Vercel Analytics (built-in)
- Google Analytics
- Sentry for error tracking

### Backend
- FastAPI metrics endpoint
- Application logs
- Health check monitoring
- Performance monitoring

## SSL/TLS

Both Vercel and Railway provide SSL certificates automatically.
For custom deployments, use Let's Encrypt.

## Backup Strategy

1. **Database Backups**
   - Automated daily backups
   - Point-in-time recovery

2. **Code Backups**
   - Git repositories (GitHub/GitLab)
   - Regular commits and tags

3. **Configuration Backups**
   - Environment variables documentation
   - Deployment configuration files
EOF

# Contributing Guide
cat > CONTRIBUTING.md << 'EOF'
# Contributing Guidelines

Thank you for considering contributing to AI Coding Coach! This document provides guidelines and instructions for contributing.

## Getting Started

1. **Fork the repository**
2. **Clone your fork**
   ```bash
   git clone https://github.com/your-username/ai-coding-coach.git
   cd ai-coding-coach
   ```
3. **Run setup script**
   ```bash
   ./scripts/setup.sh
   ```

## Development Workflow

### 1. Create a Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Your Changes
- Follow the coding standards below
- Write tests for new functionality
- Update documentation as needed

### 3. Test Your Changes
```bash
# Frontend tests
cd frontend && npm run test

# Backend tests
cd backend && python -m pytest

# Manual testing
./scripts/dev.sh
```

### 4. Commit Your Changes
```bash
git add .
git commit -m "feat: add amazing new feature"
```

Use conventional commit messages:
- `feat:` for new features
- `fix:` for bug fixes
- `docs:` for documentation
- `style:` for formatting changes
- `refactor:` for code refactoring
- `test:` for adding tests
- `chore:` for maintenance tasks

### 5. Push and Create Pull Request
```bash
git push origin feature/your-feature-name
```

Then create a Pull Request on GitHub.

## Coding Standards

### Frontend (TypeScript/React)
- Use TypeScript for type safety
- Follow React hooks best practices
- Use meaningful component names
- Implement proper error handling
- Follow the existing folder structure
- Use Tailwind CSS for styling

### Backend (Python/FastAPI)
- Follow PEP 8 style guidelines
- Use type hints
- Write docstrings for functions
- Implement proper error handling
- Use async/await for I/O operations
- Follow the existing project structure

## Code Style

### Formatting
- Frontend: Use Prettier (configured in project)
- Backend: Use Black and isort

### Linting
- Frontend: ESLint (configured in project)  
- Backend: Flake8 and mypy

## Testing

### Frontend Testing
```bash
cd frontend
npm run test        # Run tests
npm run test:watch  # Watch mode
npm run test:coverage  # Coverage report
```

### Backend Testing
```bash
cd backend
python -m pytest              # Run tests
python -m pytest --cov        # With coverage
python -m pytest -v           # Verbose output
```

## Pull Request Guidelines

### Before Submitting
- [ ] Tests pass locally
- [ ] Code follows style guidelines
- [ ] Documentation is updated
- [ ] Commit messages are clear
- [ ] Branch is up to date with main

### PR Description Template
```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement
- [ ] Other (please describe)

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests pass
- [ ] Manual testing completed

## Screenshots (if applicable)
Add screenshots of UI changes

## Checklist
- [ ] My code follows the style guidelines
- [ ] I have performed a self-review
- [ ] I have added tests that prove my fix/feature works
- [ ] New and existing tests pass locally
```

## Issue Reporting

### Bug Reports
Use the bug report template:
- Clear description of the issue
- Steps to reproduce
- Expected vs actual behavior
- Screenshots if applicable
- Environment details

### Feature Requests
Use the feature request template:
- Clear description of the feature
- Use case and benefits
- Possible implementation approach
- Any relevant mockups or examples

## Development Environment

### Required Tools
- Node.js 18+
- Python 3.8+
- Git
- Your favorite code editor (VS Code recommended)

### Recommended VS Code Extensions
- TypeScript
- Python
- Tailwind CSS IntelliSense
- Prettier
- ESLint
- GitLens

### Environment Setup
1. Install dependencies: `./scripts/setup.sh`
2. Copy environment files and add your API keys
3. Start development servers: `./scripts/dev.sh`

## Architecture Guidelines

### Frontend Architecture
- Use React functional components with hooks
- Implement proper state management
- Separate concerns (UI, logic, data)
- Use custom hooks for reusable logic
- Implement error boundaries

### Backend Architecture
- Follow FastAPI best practices
- Use dependency injection
- Implement proper logging
- Use async operations for I/O
- Follow REST API principles

## Documentation

### Code Documentation
- Add JSDoc comments for complex functions
- Use clear variable and function names
- Document API endpoints
- Update README files when needed

### API Documentation
- Use FastAPI automatic documentation
- Add example requests/responses
- Document error cases
- Keep OpenAPI schema updated

## Community

### Code of Conduct
- Be respectful and inclusive
- Help others learn and grow
- Focus on constructive feedback
- Celebrate diversity of perspectives

### Getting Help
- Check existing issues and discussions
- Ask questions in GitHub Discussions
- Join our community Discord (if available)
- Refer to documentation first

## Recognition

Contributors will be recognized in:
- README contributors section
- Release notes for significant contributions
- GitHub contributor statistics

Thank you for contributing to AI Coding Coach! 🚀
EOF

# Go back to root
cd ..

# Create GitHub Actions workflow
mkdir -p .github/workflows

cat > .github/workflows/ci.yml << 'EOF'
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test-frontend:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'
          cache: 'npm'
          cache-dependency-path: frontend/package-lock.json
          
      - name: Install dependencies
        run: cd frontend && npm ci
        
      - name: Run type check
        run: cd frontend && npm run type-check
        
      - name: Run linter
        run: cd frontend && npm run lint
        
      - name: Build frontend
        run: cd frontend && npm run build

  test-backend:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Setup Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.9'
          
      - name: Install dependencies
        run: |
          cd backend
          python -m pip install --upgrade pip
          pip install -r requirements.txt
          
      - name: Run tests
        run: |
          cd backend
          python -m pytest --cov=app --cov-report=xml
          
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          file: backend/coverage.xml
          flags: backend
          
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          scan-ref: '.'
EOF

echo "✅ Complete project structure created!"
echo ""
echo "📁 Project structure:"
echo "ai-coding-coach/"
echo "├── README.md"
echo "├── LICENSE"
echo "├── .gitignore"
echo "├── frontend/ (Next.js app)"
echo "├── backend/ (FastAPI app)"
echo "├── docs/ (Documentation)"
echo "├── scripts/ (Setup and dev scripts)"
echo "└── .github/workflows/ (CI/CD)"
echo ""
echo "🚀 Next steps:"
echo "1. cd ai-coding-coach"
echo "2. ./scripts/setup.sh"
echo "3. Add your API keys to backend/.env"
echo "4. ./scripts/dev.sh"
echo ""
echo "🎉 Happy coding!"