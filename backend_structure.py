# File: main.py
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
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
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000", "*"],  # Add your frontend URLs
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
            # Receive data from frontend
            data = await websocket.receive_text()
            message_data = json.loads(data)
            
            # Handle different message types
            if message_data.get("type") == "code_change":
                # Real-time code analysis
                response = {
                    "type": "analysis_update",
                    "client_id": client_id,
                    "timestamp": message_data.get("timestamp"),
                    "analysis": "Real-time analysis placeholder"
                }
                await websocket_manager.send_personal_message(json.dumps(response), websocket)
                
            elif message_data.get("type") == "session_start":
                # Start coding session tracking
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

# File: app/__init__.py
# This file makes the app directory a Python package

# File: app/core/__init__.py
# This file makes the core directory a Python package

# File: app/core/config.py
import os
from pydantic import BaseSettings

class Settings(BaseSettings):
    openai_api_key: str = os.getenv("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", "")
    cursor_ai_api_key: str = os.getenv("key_ef49fee6eb6bd4ba4e2785d6d92ade10d3a9fc16669b7cc9ecece261fff02183", "")
    redis_url: str = os.getenv("REDIS_URL", "redis://localhost:6379")
    environment: str = os.getenv("ENVIRONMENT", "development")
    debug: bool = os.getenv("DEBUG", "true").lower() == "true"
    
    class Config:
        env_file = ".env"

settings = Settings()

# File: app/core/logger.py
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

logger = logging.getLogger("ai-coaching-coach")

# File: app/core/websocket_manager.py
from fastapi import WebSocket
from typing import List, Dict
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
        await websocket.send_text(message)

    async def send_to_client(self, message: str, client_id: str):
        if client_id in self.active_connections:
            websocket = self.active_connections[client_id]
            await websocket.send_text(message)

    async def broadcast(self, message: str):
        for connection in self.active_connections.values():
            await connection.send_text(message)

# File: app/models/__init__.py
# This file makes the models directory a Python package

# File: app/models/schemas.py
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

# File: app/routes/__init__.py
# This file makes the routes directory a Python package

# File: app/routes/analyze.py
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

# File: app/services/__init__.py
# This file makes the services directory a Python package

# File: app/services/cursor_service.py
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

# File: app/services/gpt_service.py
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

# File: requirements.txt
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
python-multipart==0.0.6
python-dotenv==1.0.0
aiofiles==23.2.1
redis==5.0.1
httpx==0.25.2

# File: .env.example
# Copy this file to .env and fill in your actual API keys
OPENAI_API_KEY=your_openai_api_key_here
CURSOR_AI_API_KEY=your_cursor_ai_api_key_here
REDIS_URL=redis://localhost:6379
ENVIRONMENT=development
DEBUG=true

# File: README.md
# AI Coding Coach Backend

## Setup Instructions

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Set up environment variables:
```bash
cp .env.example .env
# Edit .env with your API keys
```

3. Run the server:
```bash
python main.py
```

## API Endpoints

- `GET /` - Root endpoint
- `GET /health` - Health check
- `POST /api/v1/analyze` - Full code analysis
- `POST /api/v1/suggest` - Quick suggestions
- `POST /api/v1/explain` - Detailed explanation
- `WebSocket /ws/{client_id}` - Real-time connection

## Testing

Visit `http://localhost:8000/docs` for interactive API documentation.