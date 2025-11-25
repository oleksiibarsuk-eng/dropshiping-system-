#!/bin/bash
# Fast build script with parallel execution and caching

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WEB_DIR="$PROJECT_ROOT/web"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Build start time
BUILD_START=$(date +%s)

echo -e "${GREEN}🚀 Fast Build Script${NC}"
echo "================================"

# Function to detect package manager
detect_package_manager() {
  if command -v pnpm >/dev/null 2>&1; then
    echo "pnpm"
  elif command -v npm >/dev/null 2>&1; then
    echo "npm"
  elif command -v yarn >/dev/null 2>&1; then
    echo "yarn"
  else
    echo "npm"
  fi
}

PM=$(detect_package_manager)
echo -e "${YELLOW}Using package manager: $PM${NC}"

# Function to install dependencies in parallel
install_deps_parallel() {
  echo -e "\n${GREEN}📦 Installing dependencies in parallel...${NC}"
  
  # Install root dependencies in background
  (
    cd "$PROJECT_ROOT"
    echo "Installing root dependencies..."
    if [ "$PM" = "pnpm" ] && [ -f "pnpm-lock.yaml" ]; then
      pnpm install --frozen-lockfile
    elif [ "$PM" = "pnpm" ]; then
      pnpm install
    elif [ "$PM" = "yarn" ] && [ -f "yarn.lock" ]; then
      yarn install --frozen-lockfile
    elif [ "$PM" = "yarn" ]; then
      yarn install
    elif [ -f "package-lock.json" ]; then
      npm ci
    else
      npm install
    fi
  ) &
  ROOT_PID=$!
  
  # Install web dependencies in background
  (
    cd "$WEB_DIR"
    echo "Installing web dependencies..."
    if [ "$PM" = "pnpm" ] && [ -f "pnpm-lock.yaml" ]; then
      pnpm install --frozen-lockfile
    elif [ "$PM" = "pnpm" ]; then
      pnpm install
    elif [ "$PM" = "yarn" ] && [ -f "yarn.lock" ]; then
      yarn install --frozen-lockfile
    elif [ "$PM" = "yarn" ]; then
      yarn install
    elif [ -f "package-lock.json" ]; then
      npm ci
    else
      npm install
    fi
  ) &
  WEB_PID=$!
  
  # Wait for both to complete
  wait $ROOT_PID
  ROOT_EXIT=$?
  wait $WEB_PID
  WEB_EXIT=$?
  
  if [ $ROOT_EXIT -ne 0 ] || [ $WEB_EXIT -ne 0 ]; then
    echo -e "${RED}❌ Dependency installation failed${NC}"
    exit 1
  fi
  
  echo -e "${GREEN}✅ Dependencies installed${NC}"
}

# Function to check if rebuild is needed
needs_rebuild() {
  if [ ! -d "$WEB_DIR/.next" ]; then
    return 0  # Needs rebuild
  fi
  
  # Check if package files changed
  if [ "$WEB_DIR/package.json" -nt "$WEB_DIR/.next/BUILD_ID" ] 2>/dev/null; then
    return 0  # Needs rebuild
  fi
  
  # Check if source files changed (simplified check)
  if find "$WEB_DIR/app" "$WEB_DIR/components" "$WEB_DIR/lib" -newer "$WEB_DIR/.next/BUILD_ID" 2>/dev/null | grep -q .; then
    return 0  # Needs rebuild
  fi
  
  return 1  # No rebuild needed
}

# Function to build with caching
build_with_cache() {
  echo -e "\n${GREEN}🔨 Building application...${NC}"
  
  cd "$WEB_DIR"
  
  # Set build environment variables
  export NODE_ENV=production
  export NEXT_TELEMETRY_DISABLED=1
  
  # Use placeholder values if not set
  export NEXT_PUBLIC_SUPABASE_URL=${NEXT_PUBLIC_SUPABASE_URL:-"https://placeholder.supabase.co"}
  export NEXT_PUBLIC_SUPABASE_ANON_KEY=${NEXT_PUBLIC_SUPABASE_ANON_KEY:-"placeholder-key"}
  
  if [ "$PM" = "pnpm" ]; then
    pnpm run build
  elif [ "$PM" = "yarn" ]; then
    yarn build
  else
    npm run build
  fi
  
  echo -e "${GREEN}✅ Build completed${NC}"
}

# Function to manage build cache
manage_cache() {
  echo -e "\n${YELLOW}🗑️  Managing build cache...${NC}"
  
  # Clean old build artifacts if cache is too large (optional)
  if [ -d "$WEB_DIR/.next/cache" ]; then
    CACHE_SIZE=$(du -sh "$WEB_DIR/.next/cache" 2>/dev/null | cut -f1)
    echo "Build cache size: $CACHE_SIZE"
  fi
}

# Main execution
main() {
  # Check if web directory exists
  if [ ! -d "$WEB_DIR" ]; then
    echo -e "${RED}❌ Web directory not found: $WEB_DIR${NC}"
    exit 1
  fi
  
  # Install dependencies
  install_deps_parallel
  
  # Check if rebuild is needed
  if needs_rebuild; then
    echo -e "${YELLOW}⚠️  Rebuild required${NC}"
    build_with_cache
  else
    echo -e "${GREEN}✅ Build cache is up to date${NC}"
    echo "Skipping rebuild. Use --force to force rebuild."
    if [ "$1" = "--force" ]; then
      build_with_cache
    fi
  fi
  
  # Manage cache
  manage_cache
  
  # Calculate and display build time
  BUILD_END=$(date +%s)
  BUILD_TIME=$((BUILD_END - BUILD_START))
  
  echo ""
  echo "================================"
  echo -e "${GREEN}✅ Build completed in ${BUILD_TIME}s${NC}"
  echo "================================"
}

# Run main function
main "$@"

