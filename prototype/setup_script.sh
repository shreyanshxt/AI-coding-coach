# AI Coding Coach Frontend Setup

# Create Next.js project
npx create-next-app@latest ai-coding-coach-frontend --typescript --tailwind --eslint --app

# Navigate to project directory
cd ai-coding-coach-frontend

# Install required dependencies
npm install @monaco-editor/react
npm install lucide-react
npm install @headlessui/react
npm install framer-motion
npm install axios
npm install ws
npm install @types/ws
npm install react-hot-toast
npm install recharts
npm install @radix-ui/react-tabs
npm install @radix-ui/react-dialog
npm install @radix-ui/react-progress
npm install @radix-ui/react-select
npm install class-variance-authority
npm install clsx
npm install tailwind-merge

# Create project structure
mkdir -p src/components/ui
mkdir -p src/components/editor
mkdir -p src/components/dashboard
mkdir -p src/components/layout
mkdir -p src/lib
mkdir -p src/hooks
mkdir -p src/types
mkdir -p src/services

echo "Frontend setup complete! Run 'npm run dev' to start development server."