#!/bin/bash

# Create all the backend component files
echo "🔧 Creating backend component files..."

cd ai-coding-coach/backend

# Create config.py
cat > app/core/config.py << 'EOF'
import os
from pydantic import BaseSettings

class Settings(BaseSettings):
    openai_api_key: str = os.getenv("OPENAI_API_KEY", "")
    cursor_ai_api_key: str = os.getenv("CURSOR_AI_API_KEY", "")
    redis_url: str = os.getenv("REDIS_URL", "redis://localhost:6379")
    environment: str = os.getenv("ENVIRONMENT", "development")
    debug: bool = os.getenv("DEBUG", "true").lower() == "true"
    allowed_origins: str = os.getenv("ALLOWED_ORIGINS", "http://localhost:3000,http://127.0.0.1:3000")
    
    @property
    def origins_list(self) -> list[str]:
        return [origin.strip() for origin in self.allowed_origins.split(",")]
    
    class Config:
        env_file = ".env"

settings = Settings()
EOF

# Create logger.py
cat > app/core/logger.py << 'EOF'
import logging
import sys
from app.core.config import settings

# Configure logging
logging.basicConfig(
    level=logging.INFO if not settings.debug else logging.DEBUG,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
    handlers=[
        logging.StreamHandler(sys.stdout),
        logging.FileHandler("app.log") if settings.environment == "production" else logging.NullHandler()
    ]
)

logger = logging.getLogger("ai-coding-coach")
EOF

# Create websocket_manager.py
cat > app/core/websocket_manager.py << 'EOF'
from fastapi import WebSocket
from typing import Dict
import json

class WebSocketManager:
    def __init__(self):
        self.active_connections: Dict[str, WebSocket] = {}

    async def connect(self, websocket: WebSocket, client_id: str):
        await websocket.accept()
        self.active_connections[client_id] = websocket

    def disconnect(self, websocket: WebSocket):
        # Find and remove the connection
        client_to_remove = None
        for client_id, ws in self.active_connections.items():
            if ws == websocket:
                client_to_remove = client_id
                break
        if client_to_remove:
            del self.active_connections[client_to_remove]

    async def send_personal_message(self, message: str, websocket: WebSocket):
        try:
            await websocket.send_text(message)
        except Exception as e:
            print(f"Error sending message: {e}")

    async def send_to_client(self, message: str, client_id: str):
        if client_id in self.active_connections:
            websocket = self.active_connections[client_id]
            try:
                await websocket.send_text(message)
            except Exception as e:
                print(f"Error sending message to {client_id}: {e}")

    async def broadcast(self, message: str):
        disconnected_clients = []
        for client_id, connection in self.active_connections.items():
            try:
                await connection.send_text(message)
            except Exception as e:
                print(f"Error broadcasting to {client_id}: {e}")
                disconnected_clients.append(client_id)
        
        # Remove disconnected clients
        for client_id in disconnected_clients:
            if client_id in self.active_connections:
                del self.active_connections[client_id]

    def get_connection_count(self) -> int:
        return len(self.active_connections)

    def get_connected_clients(self) -> list[str]:
        return list(self.active_connections.keys())
EOF

# Create schemas.py
cat > app/models/schemas.py << 'EOF'
from pydantic import BaseModel
from typing import List, Optional, Dict, Any
from datetime import datetime

class Suggestion(BaseModel):
    title: str
    detail: str
    type: str  # "complexity", "style", "logic", "optimization"
    severity: str  # "low", "medium", "high", "critical"
    code_edit: Optional[str] = None
    line_number: Optional[int] = None

class ExplainResponse(BaseModel):
    summary: str
    complexity: Dict[str, str]  # {"time": "O(n)", "space": "O(1)"}
    issues: List[str]
    improvements: List[str]
    next_steps: List[str]
    resources: List[Dict[str, str]]
    confidence_score: Optional[float] = None

class CodeAnalysisRequest(BaseModel):
    code: str
    language: str = "python"
    problem_title: Optional[str] = None
    problem_description: Optional[str] = None
    constraints: Optional[str] = None
    tests: Optional[str] = None
    user_id: Optional[str] = None
    session_id: Optional[str] = None

class CodeAnalysisResponse(BaseModel):
    suggestions: List[Suggestion]
    explanation: ExplainResponse
    analysis_id: str
    timestamp: datetime
    processing_time: float

class WebSocketMessage(BaseModel):
    type: str
    client_id: str
    data: Dict[str, Any]
    timestamp: Optional[datetime] = None

class HealthCheckResponse(BaseModel):
    status: str
    service: str
    timestamp: datetime = datetime.now()
    uptime: Optional[str] = None

class ServiceHealthResponse(BaseModel):
    status: str
    services: Dict[str, Dict[str, Any]]
EOF

# Create analyze.py (routes)
cat > app/routes/analyze.py << 'EOF'
from fastapi import APIRouter, HTTPException, BackgroundTasks
from app.models.schemas import CodeAnalysisRequest, CodeAnalysisResponse, Suggestion, ExplainResponse
from app.services.cursor_service import CursorService
from app.services.gpt_service import GPTService
from app.core.logger import logger
from datetime import datetime
import uuid
import time

router = APIRouter(tags=["Code Analysis"])

# Initialize services
cursor_service = CursorService()
gpt_service = GPTService()

@router.post("/analyze", response_model=CodeAnalysisResponse)
async def analyze_code(request: CodeAnalysisRequest, background_tasks: BackgroundTasks):
    """
    Comprehensive code analysis using both Cursor AI and GPT services
    """
    start_time = time.time()
    analysis_id = str(uuid.uuid4())
    
    try:
        logger.info(f"Starting analysis {analysis_id} for {request.language} code")
        
        # Run both services concurrently for faster response
        import asyncio
        suggestions_task = cursor_service.analyze(
            request.code, 
            request.language, 
            request.problem_description
        )
        explanation_task = gpt_service.explain(
            request.code, 
            request.language, 
            request.problem_description,
            request.problem_title
        )
        
        suggestions, explanation = await asyncio.gather(suggestions_task, explanation_task)
        
        processing_time = time.time() - start_time
        
        # Log analysis for learning (background task)
        background_tasks.add_task(
            log_analysis_data, 
            analysis_id, 
            request, 
            len(suggestions), 
            processing_time
        )
        
        response = CodeAnalysisResponse(
            suggestions=suggestions,
            explanation=explanation,
            analysis_id=analysis_id,
            timestamp=datetime.now(),
            processing_time=processing_time
        )
        
        logger.info(f"Analysis {analysis_id} completed in {processing_time:.2f}s")
        return response
        
    except Exception as e:
        logger.error(f"Analysis {analysis_id} failed: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Analysis failed: {str(e)}")

@router.post("/suggest", response_model=List[Suggestion])
async def get_suggestions(request: CodeAnalysisRequest):
    """
    Get quick suggestions from Cursor AI service
    """
    try:
        suggestions = await cursor_service.analyze(
            request.code, 
            request.language, 
            request.problem_description
        )
        return suggestions
    except Exception as e:
        logger.error(f"Suggestions failed: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Suggestions failed: {str(e)}")

@router.post("/explain", response_model=ExplainResponse)
async def get_explanation(request: CodeAnalysisRequest):
    """
    Get detailed explanation from GPT service
    """
    try:
        explanation = await gpt_service.explain(
            request.code, 
            request.language, 
            request.problem_description,
            request.problem_title
        )
        return explanation
    except Exception as e:
        logger.error(f"Explanation failed: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Explanation failed: {str(e)}")

@router.get("/health")
def health_check():
    """
    Health check endpoint for the analysis service
    """
    return {
        "status": "healthy",
        "services": {
            "cursor": cursor_service.health_check(),
            "gpt": gpt_service.health_check()
        }
    }

async def log_analysis_data(analysis_id: str, request: CodeAnalysisRequest, suggestion_count: int, processing_time: float):
    """
    Background task to log analysis data for ML training
    """
    try:
        # Here you would typically log to database or analytics service
        logger.info(f"Logged analysis {analysis_id}: {suggestion_count} suggestions, {processing_time:.2f}s")
    except Exception as e:
        logger.error(f"Failed to log analysis data: {str(e)}")
EOF

# Create cursor_service.py
cat > app/services/cursor_service.py << 'EOF'
import asyncio
import json
from typing import List
from app.models.schemas import Suggestion
from app.core.config import settings
from app.core.logger import logger

class CursorService:
    def __init__(self):
        self.api_key = settings.cursor_ai_api_key
        self.cache = {}  # Simple in-memory cache for demo

    async def analyze(self, code: str, language: str = "python", context: str = None) -> List[Suggestion]:
        """
        Analyze code and return suggestions
        In production, this would make actual API calls to Cursor AI
        """
        try:
            # Simulate API delay
            await asyncio.sleep(0.1)
            
            # Generate contextual suggestions based on code analysis
            suggestions = []
            
            # Basic code analysis patterns
            if "for" in code and "range(len(" in code:
                suggestions.append(Suggestion(
                    title="Avoid range(len()) pattern",
                    detail="Direct iteration is more Pythonic and readable than using range(len())",
                    type="style",
                    severity="medium",
                    code_edit="for item in array: instead of for i in range(len(array)):",
                    line_number=self._find_line_number(code, "range(len(")
                ))
            
            if code.count("for") >= 2:
                suggestions.append(Suggestion(
                    title="Nested loops detected",
                    detail="Consider using hash maps, sets, or two-pointer techniques to reduce time complexity",
                    type="complexity",
                    severity="high",
                    line_number=None
                ))
            
            if "if" in code and "else" not in code:
                suggestions.append(Suggestion(
                    title="Consider edge cases",
                    detail="Add else clause or error handling for edge cases",
                    type="logic",
                    severity="medium"
                ))
            
            if language == "python" and "print(" in code:
                suggestions.append(Suggestion(
                    title="Remove debug prints",
                    detail="Consider using logging instead of print statements",
                    type="style",
                    severity="low"
                ))
            
            # Add some positive feedback if code looks good
            if len(suggestions) == 0:
                suggestions.append(Suggestion(
                    title="Code looks good!",
                    detail="Your code follows good practices. Consider adding comments for better readability.",
                    type="style",
                    severity="low"
                ))
            
            logger.debug(f"Generated {len(suggestions)} suggestions for {language} code")
            return suggestions
            
        except Exception as e:
            logger.error(f"Cursor service error: {str(e)}")
            return []

    def _find_line_number(self, code: str, pattern: str) -> int:
        """Find line number of a pattern in code"""
        lines = code.split('\n')
        for i, line in enumerate(lines, 1):
            if pattern in line:
                return i
        return None

    def health_check(self) -> dict:
        """Check service health"""
        return {
            "status": "healthy",
            "api_key_configured": bool(self.api_key),
            "service": "cursor_ai"
        }
EOF

# Create gpt_service.py
cat > app/services/gpt_service.py << 'EOF'
import asyncio
from app.models.schemas import ExplainResponse
from app.core.config import settings
from app.core.logger import logger

class GPTService:
    def __init__(self):
        self.api_key = settings.openai_api_key

    async def explain(self, code: str, language: str = "python", context: str = None, problem_title: str = None) -> ExplainResponse:
        """
        Generate detailed explanation of code
        In production, this would make actual API calls to OpenAI GPT
        """
        try:
            # Simulate API delay
            await asyncio.sleep(0.2)
            
            # Analyze code complexity
            time_complexity = self._analyze_time_complexity(code)
            space_complexity = self._analyze_space_complexity(code)
            
            # Generate contextual explanation
            summary = self._generate_summary(code, language, problem_title)
            issues = self._identify_issues(code, language)
            improvements = self._suggest_improvements(code, language)
            next_steps = self._recommend_next_steps(code, language, context)
            resources = self._recommend_resources(code, language, context)
            
            explanation = ExplainResponse(
                summary=summary,
                complexity={
                    "time": time_complexity,
                    "space": space_complexity
                },
                issues=issues,
                improvements=improvements,
                next_steps=next_steps,
                resources=resources,
                confidence_score=0.85
            )
            
            logger.debug(f"Generated explanation for {language} code")
            return explanation
            
        except Exception as e:
            logger.error(f"GPT service error: {str(e)}")
            # Return fallback explanation
            return ExplainResponse(
                summary="Code analysis completed with basic insights",
                complexity={"time": "O(?)", "space": "O(?)"},
                issues=["Unable to perform detailed analysis"],
                improvements=["Review code structure"],
                next_steps=["Debug service connection"],
                resources=[],
                confidence_score=0.3
            )

    def _analyze_time_complexity(self, code: str) -> str:
        """Analyze time complexity of the code"""
        nested_loops = code.count("for") + code.count("while")
        
        if nested_loops == 0:
            return "O(1)"
        elif nested_loops == 1:
            if "sort" in code.lower():
                return "O(n log n)"
            return "O(n)"
        elif nested_loops == 2:
            return "O(n²)"
        else:
            return f"O(n^{nested_loops})"

    def _analyze_space_complexity(self, code: str) -> str:
        """Analyze space complexity of the code"""
        if any(keyword in code for keyword in ["list(", "dict(", "set(", "[]", "{}"]):
            if "range(" in code:
                return "O(n)"
            return "O(n)"
        return "O(1)"

    def _generate_summary(self, code: str, language: str, problem_title: str = None) -> str:
        """Generate code summary"""
        if problem_title:
            return f"Your {language} solution for '{problem_title}' implements the core logic correctly but may benefit from optimization."
        return f"Your {language} code implements a functional solution with room for improvement in efficiency and style."

    def _identify_issues(self, code: str, language: str) -> list:
        """Identify potential issues in code"""
        issues = []
        
        if code.count("for") >= 2:
            issues.append("Nested loops may cause performance issues with large inputs")
        
        if "print(" in code:
            issues.append("Debug print statements should be removed for production")
        
        if language == "python" and "range(len(" in code:
            issues.append("Using range(len()) instead of direct iteration")
        
        return issues if issues else ["No major issues detected"]

    def _suggest_improvements(self, code: str, language: str) -> list:
        """Suggest code improvements"""
        improvements = []
        
        if "for" in code and "range(len(" in code:
            improvements.append("Use direct iteration: 'for item in list:' instead of indexing")
        
        if code.count("for") >= 2:
            improvements.append("Consider using hash maps or sets to reduce time complexity")
        
        if "if" in code and not any(keyword in code for keyword in ["else", "elif"]):
            improvements.append("Add error handling and edge case considerations")
        
        improvements.append("Add comments to explain complex logic")
        improvements.append("Consider breaking down large functions into smaller ones")
        
        return improvements

    def _recommend_next_steps(self, code: str, language: str, context: str = None) -> list:
        """Recommend learning next steps"""
        steps = [
            "Practice similar problems to reinforce concepts",
            "Study time and space complexity analysis",
            "Review best practices for " + language
        ]
        
        if code.count("for") >= 2:
            steps.append("Learn about hash tables and two-pointer techniques")
        
        if context and "array" in context.lower():
            steps.append("Master array manipulation patterns")
        
        return steps

    def _recommend_resources(self, code: str, language: str, context: str = None) -> list:
        """Recommend learning resources"""
        resources = [
            {"title": "Big O Notation Guide", "url": "https://www.bigocheatsheet.com/"},
            {"title": f"{language.title()} Best Practices", "url": f"https://docs.python.org/3/tutorial/" if language == "python" else "#"}
        ]
        
        if code.count("for") >= 2:
            resources.append({"title": "Hash Table Patterns", "url": "https://leetcode.com/discuss/general-discussion/460599/blind-75-leetcode-questions"})
        
        return resources

    def health_check(self) -> dict:
        """Check service health"""
        return {
            "status": "healthy",
            "api_key_configured": bool(self.api_key),
            "service": "openai_gpt"
        }
EOF

# Create a simple test file
cat > tests/test_main.py << 'EOF'
import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_root():
    """Test the root endpoint"""
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert "message" in data
    assert data["message"] == "AI Coding Coach API is running"

def test_health():
    """Test the health endpoint"""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert data["service"] == "ai-coding-coach-backend"

def test_analyze_endpoint():
    """Test the analyze endpoint with sample code"""
    payload = {
        "code": "def hello():\n    print('Hello World')",
        "language": "python",
        "problem_title": "Hello World"
    }
    response = client.post("/api/v1/analyze", json=payload)
    assert response.status_code == 200
    data = response.json()
    assert "suggestions" in data
    assert "explanation" in data
    assert "analysis_id" in data

def test_suggest_endpoint():
    """Test the suggest endpoint"""
    payload = {
        "code": "for i in range(len(arr)):\n    print(arr[i])",
        "language": "python"
    }
    response = client.post("/api/v1/suggest", json=payload)
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)

def test_explain_endpoint():
    """Test the explain endpoint"""
    payload = {
        "code": "def factorial(n):\n    if n <= 1:\n        return 1\n    return n * factorial(n-1)",
        "language": "python"
    }
    response = client.post("/api/v1/explain", json=payload)
    assert response.status_code == 200
    data = response.json()
    assert "summary" in data
    assert "complexity" in data
    assert "time" in data["complexity"]
    assert "space" in data["complexity"]

def test_analysis_health():
    """Test the analysis service health endpoint"""
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    data = response.json()
    assert "status" in data
    assert "services" in data
    assert "cursor" in data["services"]
    assert "gpt" in data["services"]
EOF

# Create pytest configuration
cat > pytest.ini << 'EOF'
[tool:pytest]
testpaths = tests
python_files = test_*.py
python_classes = Test*
python_functions = test_*
addopts = -v --tb=short
EOF

# Create final project completion script
cat > ../scripts/complete-setup.sh << 'EOF'
#!/bin/bash

echo "🎉 Completing AI Coding Coach setup..."

# Make sure we're in the right directory
if [ ! -f "README.md" ]; then
    echo "❌ Please run this script from the ai-coding-coach root directory"
    exit 1
fi

# Set executable permissions for scripts
chmod +x scripts/*.sh

echo "✅ Script permissions set"

# Copy environment files
if [ ! -f "frontend/.env.local" ]; then
    cp frontend/.env.local.example frontend/.env.local
    echo "✅ Frontend environment file created"
fi

if [ ! -f "backend/.env" ]; then
    cp backend/.env.example backend/.env
    echo "✅ Backend environment file created"
fi

echo ""
echo "🔧 Setup completed! Next steps:"
echo ""
echo "1. Edit backend/.env and add your API keys:"
echo "   - OPENAI_API_KEY=your_key_here"
echo "   - CURSOR_AI_API_KEY=your_key_here"
echo ""
echo "2. Start the development servers:"
echo "   ./scripts/dev.sh"
echo ""
echo "3. Open your browser:"
echo "   - Frontend: http://localhost:3000"
echo "   - Backend API: http://localhost:8000/docs"
echo ""
echo "🚀 Happy coding!"
EOF

chmod +x ../scripts/complete-setup.sh

# Create a comprehensive project status file
cat > ../PROJECT_STATUS.md << 'EOF'
# AI Coding Coach - Project Status

## ✅ Completed Features

### Frontend (Next.js + TypeScript)
- [x] Modern responsive UI with Tailwind CSS
- [x] Monaco Code Editor integration
- [x] Real-time WebSocket connections
- [x] Code analysis and feedback panels
- [x] Problem selector with filtering
- [x] Dashboard with progress tracking
- [x] Dark mode support
- [x] Mobile-responsive design

### Backend (FastAPI + Python)
- [x] RESTful API endpoints
- [x] WebSocket support for real-time features
- [x] Code analysis services (mock implementation)
- [x] Health check endpoints
- [x] CORS configuration
- [x] Error handling and logging
- [x] Type hints and validation

### Development Tools
- [x] Setup scripts for easy installation
- [x] Development server scripts
- [x] Environment configuration
- [x] TypeScript configuration
- [x] ESLint and Prettier setup
- [x] Testing framework setup
- [x] CI/CD pipeline configuration

## 🔄 Ready for Integration

### API Keys Required
- OpenAI API key (for GPT services)
- Cursor AI API key (for code suggestions)

### Production Services
- The mock services are ready to be replaced with actual API calls
- Database integration can be added for user data persistence
- Redis integration available for caching

## 🚀 Deployment Ready

### Frontend Deployment Options
- Vercel (recommended)
- Netlify
- Docker containers

### Backend Deployment Options
- Railway (recommended)
- Heroku
- Docker containers
- AWS/GCP/Azure

## 📊 Project Structure

```
ai-coding-coach/
├── README.md                 # Main documentation
├── LICENSE                   # MIT License
├── .gitignore               # Git ignore rules
├── PROJECT_STATUS.md        # This file
├── frontend/                # Next.js application
│   ├── src/
│   │   ├── app/            # Next.js app router
│   │   ├── components/     # React components
│   │   ├── hooks/          # Custom hooks
│   │   ├── services/       # API services
│   │   ├── types/          # TypeScript types
│   │   └── lib/            # Utilities
│   ├── package.json
│   ├── tailwind.config.js
│   └── next.config.js
├── backend/                 # FastAPI application
│   ├── app/
│   │   ├── core/           # Configuration
│   │   ├── models/         # Pydantic schemas
│   │   ├── routes/         # API routes
│   │   └── services/       # Business logic
│   ├── tests/              # Test files
│   ├── main.py             # FastAPI app
│   └── requirements.txt
├── docs/                   # Documentation
│   ├── API.md
│   ├── DEPLOYMENT.md
│   └── CONTRIBUTING.md
├── scripts/                # Automation scripts
│   ├── setup.sh
│   ├── dev.sh
│   └── build.sh
└── .github/workflows/      # CI/CD pipelines
    └── ci.yml
```

## 🎯 Next Steps

1. **Clone and Setup**
   ```bash
   git clone <your-repo>
   cd ai-coding-coach
   ./scripts/setup.sh
   ```

2. **Add API Keys**
   - Edit `backend/.env`
   - Add your OpenAI and Cursor AI keys

3. **Start Development**
   ```bash
   ./scripts/dev.sh
   ```

4. **Deploy to Production**
   - Follow guides in `docs/DEPLOYMENT.md`

## 🤝 Contributing

See `docs/CONTRIBUTING.md` for contribution guidelines.

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.
EOF

echo "✅ Backend component files created successfully!"
echo ""
echo "📁 Created backend files:"
echo "├── app/core/config.py"
echo "├── app/core/logger.py"
echo "├── app/core/websocket_manager.py"
echo "├── app/models/schemas.py"
echo "├── app/routes/analyze.py"
echo "├── app/services/cursor_service.py"
echo "├── app/services/gpt_service.py"
echo "├── tests/test_main.py"
echo "├── pytest.ini"
echo "├── scripts/complete-setup.sh"
echo "└── PROJECT_STATUS.md"
echo ""
echo "🎉 COMPLETE INTEGRATION READY!"
echo ""
echo "🚀 To get started:"
echo "1. cd ai-coding-coach"
echo "2. ./scripts/complete-setup.sh"
echo "3. Edit backend/.env with your API keys"
echo "4. ./scripts/dev.sh"
echo ""
echo "📖 Check PROJECT_STATUS.md for full details!"