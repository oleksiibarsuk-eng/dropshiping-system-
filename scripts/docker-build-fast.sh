#!/bin/bash
# Fast Docker build script with BuildKit and caching

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Build start time
BUILD_START=$(date +%s)

echo -e "${GREEN}🐳 Fast Docker Build Script${NC}"
echo "================================"

# Enable Docker BuildKit
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Function to check Docker BuildKit
check_buildkit() {
  if ! docker buildx version >/dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Docker Buildx not found. Installing...${NC}"
    docker buildx install
  fi
  
  echo -e "${GREEN}✅ Docker BuildKit enabled${NC}"
}

# Function to create buildx builder
setup_builder() {
  BUILDER_NAME="dropshipping-builder"
  
  if ! docker buildx ls | grep -q "$BUILDER_NAME"; then
    echo -e "${BLUE}📦 Creating buildx builder: $BUILDER_NAME${NC}"
    docker buildx create --name "$BUILDER_NAME" --use --bootstrap
  else
    echo -e "${GREEN}✅ Using existing builder: $BUILDER_NAME${NC}"
    docker buildx use "$BUILDER_NAME"
  fi
}

# Function to build web image with cache
build_web_image() {
  echo -e "\n${GREEN}🔨 Building web image...${NC}"
  
  cd "$PROJECT_ROOT/web"
  
  docker buildx build \
    --file Dockerfile \
    --tag dropshipping-web:latest \
    --tag dropshipping-web:$(git rev-parse --short HEAD 2>/dev/null || echo "dev") \
    --cache-from type=local,src=/tmp/.buildx-cache/web \
    --cache-to type=local,dest=/tmp/.buildx-cache/web,mode=max \
    --load \
    --progress=plain \
    .
  
  echo -e "${GREEN}✅ Web image built${NC}"
}

# Function to build web dev image
build_web_dev_image() {
  echo -e "\n${GREEN}🔨 Building web dev image...${NC}"
  
  cd "$PROJECT_ROOT/web"
  
  docker buildx build \
    --file Dockerfile.dev \
    --tag dropshipping-web-dev:latest \
    --cache-from type=local,src=/tmp/.buildx-cache/web-dev \
    --cache-to type=local,dest=/tmp/.buildx-cache/web-dev,mode=max \
    --load \
    --progress=plain \
    .
  
  echo -e "${GREEN}✅ Web dev image built${NC}"
}

# Function to build Supabase functions image
build_functions_image() {
  if [ ! -d "$PROJECT_ROOT/supabase/functions" ]; then
    echo -e "${YELLOW}⚠️  Supabase functions directory not found, skipping...${NC}"
    return
  fi
  
  echo -e "\n${GREEN}🔨 Building Supabase functions image...${NC}"
  
  cd "$PROJECT_ROOT/supabase/functions"
  
  docker buildx build \
    --file Dockerfile \
    --tag dropshipping-supabase-functions:latest \
    --cache-from type=local,src=/tmp/.buildx-cache/functions \
    --cache-to type=local,dest=/tmp/.buildx-cache/functions,mode=max \
    --load \
    --progress=plain \
    .
  
  echo -e "${GREEN}✅ Supabase functions image built${NC}"
}

# Function to build all services in parallel
build_all_parallel() {
  echo -e "\n${BLUE}🚀 Building all services in parallel...${NC}"
  
  # Create cache directories
  mkdir -p /tmp/.buildx-cache/{web,web-dev,functions}
  
  # Build in parallel
  build_web_image &
  WEB_PID=$!
  
  build_web_dev_image &
  WEB_DEV_PID=$!
  
  build_functions_image &
  FUNCTIONS_PID=$!
  
  # Wait for all builds
  wait $WEB_PID
  WEB_EXIT=$?
  
  wait $WEB_DEV_PID
  WEB_DEV_EXIT=$?
  
  wait $FUNCTIONS_PID
  FUNCTIONS_EXIT=$?
  
  if [ $WEB_EXIT -ne 0 ] || [ $WEB_DEV_EXIT -ne 0 ] || [ $FUNCTIONS_EXIT -ne 0 ]; then
    echo -e "${RED}❌ Some builds failed${NC}"
    exit 1
  fi
  
  echo -e "${GREEN}✅ All images built successfully${NC}"
}

# Function to build with docker-compose
build_with_compose() {
  echo -e "\n${BLUE}🐳 Building with docker-compose...${NC}"
  
  cd "$PROJECT_ROOT"
  
  docker-compose build \
    --parallel \
    --progress=plain
  
  echo -e "${GREEN}✅ Docker Compose build completed${NC}"
}

# Function to show build cache info
show_cache_info() {
  echo -e "\n${YELLOW}📊 Build Cache Information${NC}"
  echo "================================"
  
  if [ -d /tmp/.buildx-cache ]; then
    echo "Cache location: /tmp/.buildx-cache"
    du -sh /tmp/.buildx-cache/* 2>/dev/null | while read size dir; do
      echo "  $dir: $size"
    done
  else
    echo "No build cache found"
  fi
}

# Main execution
main() {
  local BUILD_TYPE="${1:-all}"
  
  # Check Docker
  if ! command -v docker >/dev/null 2>&1; then
    echo -e "${RED}❌ Docker not found. Please install Docker.${NC}"
    exit 1
  fi
  
  # Setup BuildKit
  check_buildkit
  setup_builder
  
  # Build based on type
  case "$BUILD_TYPE" in
    web)
      build_web_image
      ;;
    web-dev)
      build_web_dev_image
      ;;
    functions)
      build_functions_image
      ;;
    parallel)
      build_all_parallel
      ;;
    compose)
      build_with_compose
      ;;
    all|*)
      build_all_parallel
      ;;
  esac
  
  # Show cache info
  show_cache_info
  
  # Calculate and display build time
  BUILD_END=$(date +%s)
  BUILD_TIME=$((BUILD_END - BUILD_START))
  
  echo ""
  echo "================================"
  echo -e "${GREEN}✅ Docker build completed in ${BUILD_TIME}s${NC}"
  echo "================================"
  echo ""
  echo "Usage:"
  echo "  docker-compose up -d    # Start services"
  echo "  docker-compose logs -f  # View logs"
}

# Run main function
main "$@"

