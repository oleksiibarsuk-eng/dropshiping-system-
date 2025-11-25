#!/bin/bash
# Build metrics and performance tracking script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
METRICS_DIR="$PROJECT_ROOT/tmp/build-metrics"
WEB_DIR="$PROJECT_ROOT/web"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Create metrics directory
mkdir -p "$METRICS_DIR"

# Function to get current timestamp
get_timestamp() {
  date +"%Y-%m-%d %H:%M:%S"
}

# Function to track build start
track_build_start() {
  BUILD_ID=$(date +%s)
  echo "$BUILD_ID" > "$METRICS_DIR/.current-build"
  echo "$(get_timestamp)" > "$METRICS_DIR/.build-start-time"
  echo "$BUILD_ID"
}

# Function to track build end
track_build_end() {
  if [ ! -f "$METRICS_DIR/.current-build" ]; then
    echo -e "${YELLOW}⚠️  No active build found${NC}"
    return
  fi
  
  BUILD_ID=$(cat "$METRICS_DIR/.current-build")
  START_TIME=$(cat "$METRICS_DIR/.build-start-time")
  END_TIME=$(get_timestamp)
  
  START_EPOCH=$(date -j -f "%Y-%m-%d %H:%M:%S" "$START_TIME" +%s 2>/dev/null || date -d "$START_TIME" +%s 2>/dev/null)
  END_EPOCH=$(date +%s)
  DURATION=$((END_EPOCH - START_EPOCH))
  
  # Save build metrics
  METRICS_FILE="$METRICS_DIR/build-${BUILD_ID}.json"
  cat > "$METRICS_FILE" <<EOF
{
  "build_id": "$BUILD_ID",
  "start_time": "$START_TIME",
  "end_time": "$END_TIME",
  "duration_seconds": $DURATION,
  "build_type": "${1:-unknown}",
  "git_commit": "$(git rev-parse --short HEAD 2>/dev/null || echo 'unknown')",
  "git_branch": "$(git branch --show-current 2>/dev/null || echo 'unknown')"
}
EOF
  
  # Clean up
  rm -f "$METRICS_DIR/.current-build" "$METRICS_DIR/.build-start-time"
  
  echo "$DURATION"
}

# Function to get build statistics
get_build_stats() {
  if [ ! -d "$METRICS_DIR" ]; then
    echo -e "${YELLOW}⚠️  Metrics directory not found${NC}"
    return
  fi
  
  # Check if any JSON files exist
  JSON_COUNT=$(ls -1 "$METRICS_DIR"/build-*.json 2>/dev/null | wc -l | tr -d ' ')
  if [ "$JSON_COUNT" -eq 0 ]; then
    echo -e "${YELLOW}⚠️  No build metrics found${NC}"
    return
  fi
  
  echo -e "${BLUE}📊 Build Statistics${NC}"
  echo "================================"
  
  # Calculate average build time
  TOTAL_BUILDS=0
  TOTAL_TIME=0
  MIN_TIME=999999
  MAX_TIME=0
  
  for file in "$METRICS_DIR"/build-*.json; do
    if [ -f "$file" ]; then
      if command -v jq >/dev/null 2>&1; then
        DURATION=$(jq -r '.duration_seconds' "$file" 2>/dev/null || echo "0")
      else
        # Fallback: extract duration using grep/sed if jq is not available
        DURATION=$(grep -o '"duration_seconds":[0-9]*' "$file" 2>/dev/null | grep -o '[0-9]*' || echo "0")
      fi
      if [ "$DURATION" != "null" ] && [ "$DURATION" != "0" ] && [ -n "$DURATION" ]; then
        TOTAL_BUILDS=$((TOTAL_BUILDS + 1))
        TOTAL_TIME=$((TOTAL_TIME + DURATION))
        
        if [ $DURATION -lt $MIN_TIME ]; then
          MIN_TIME=$DURATION
        fi
        if [ $DURATION -gt $MAX_TIME ]; then
          MAX_TIME=$DURATION
        fi
      fi
    fi
  done
  
  if [ $TOTAL_BUILDS -gt 0 ]; then
    AVG_TIME=$((TOTAL_TIME / TOTAL_BUILDS))
    
    echo "Total builds: $TOTAL_BUILDS"
    echo "Average time: ${AVG_TIME}s"
    echo "Min time: ${MIN_TIME}s"
    echo "Max time: ${MAX_TIME}s"
    echo ""
    
    # Show recent builds
    echo -e "${BLUE}Recent builds:${NC}"
    ls -t "$METRICS_DIR"/build-*.json 2>/dev/null | head -5 | while read file; do
      if command -v jq >/dev/null 2>&1; then
        BUILD_ID=$(jq -r '.build_id' "$file" 2>/dev/null)
        DURATION=$(jq -r '.duration_seconds' "$file" 2>/dev/null)
        BUILD_TYPE=$(jq -r '.build_type' "$file" 2>/dev/null)
        TIME=$(jq -r '.start_time' "$file" 2>/dev/null)
      else
        # Fallback parsing without jq
        BUILD_ID=$(grep -o '"build_id":"[^"]*"' "$file" 2>/dev/null | cut -d'"' -f4 || echo "unknown")
        DURATION=$(grep -o '"duration_seconds":[0-9]*' "$file" 2>/dev/null | grep -o '[0-9]*' || echo "0")
        BUILD_TYPE=$(grep -o '"build_type":"[^"]*"' "$file" 2>/dev/null | cut -d'"' -f4 || echo "unknown")
        TIME=$(grep -o '"start_time":"[^"]*"' "$file" 2>/dev/null | cut -d'"' -f4 || echo "unknown")
      fi
      
      if [ "$DURATION" != "null" ] && [ -n "$DURATION" ] && [ "$DURATION" != "0" ]; then
        echo "  [$BUILD_TYPE] ${DURATION}s - $TIME"
      fi
    done
  else
    echo "No valid build metrics found"
  fi
}

# Function to compare builds
compare_builds() {
  if [ $# -lt 2 ]; then
    echo -e "${RED}Usage: compare_builds <build_id_1> <build_id_2>${NC}"
    return
  fi
  
  BUILD1="$METRICS_DIR/build-${1}.json"
  BUILD2="$METRICS_DIR/build-${2}.json"
  
  if [ ! -f "$BUILD1" ] || [ ! -f "$BUILD2" ]; then
    echo -e "${RED}❌ One or both build files not found${NC}"
    return
  fi
  
  if command -v jq >/dev/null 2>&1; then
    DURATION1=$(jq -r '.duration_seconds' "$BUILD1" 2>/dev/null || echo "0")
    DURATION2=$(jq -r '.duration_seconds' "$BUILD2" 2>/dev/null || echo "0")
  else
    DURATION1=$(grep -o '"duration_seconds":[0-9]*' "$BUILD1" 2>/dev/null | grep -o '[0-9]*' || echo "0")
    DURATION2=$(grep -o '"duration_seconds":[0-9]*' "$BUILD2" 2>/dev/null | grep -o '[0-9]*' || echo "0")
  fi
  
  DIFF=$((DURATION2 - DURATION1))
  PERCENTAGE=$((DIFF * 100 / DURATION1))
  
  echo -e "${BLUE}📊 Build Comparison${NC}"
  echo "================================"
  echo "Build $1: ${DURATION1}s"
  echo "Build $2: ${DURATION2}s"
  echo "Difference: ${DIFF}s (${PERCENTAGE}%)"
  
  if [ $DIFF -lt 0 ]; then
    echo -e "${GREEN}✅ Build $2 is faster${NC}"
  elif [ $DIFF -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Build $2 is slower${NC}"
  else
    echo -e "${GREEN}✅ Builds are equal${NC}"
  fi
}

# Function to generate build report
generate_report() {
  REPORT_FILE="$METRICS_DIR/build-report-$(date +%Y%m%d-%H%M%S).txt"
  
  {
    echo "Build Performance Report"
    echo "Generated: $(get_timestamp)"
    echo "================================"
    echo ""
    get_build_stats
    echo ""
    echo "================================"
    echo "Build Metrics Directory: $METRICS_DIR"
  } > "$REPORT_FILE"
  
  echo -e "${GREEN}✅ Report generated: $REPORT_FILE${NC}"
  cat "$REPORT_FILE"
}

# Function to alert on slow builds
check_slow_builds() {
  THRESHOLD=${1:-300}  # Default 5 minutes
  
  if [ ! -d "$METRICS_DIR" ]; then
    return
  fi
  
  for file in "$METRICS_DIR"/build-*.json; do
    if [ -f "$file" ]; then
      DURATION=$(jq -r '.duration_seconds' "$file" 2>/dev/null || echo "0")
      if [ "$DURATION" != "null" ] && [ "$DURATION" -gt "$THRESHOLD" ]; then
        BUILD_ID=$(jq -r '.build_id' "$file" 2>/dev/null)
        TIME=$(jq -r '.start_time' "$file" 2>/dev/null)
        echo -e "${RED}⚠️  Slow build detected: Build $BUILD_ID took ${DURATION}s (threshold: ${THRESHOLD}s) at $TIME${NC}"
      fi
    fi
  done
}

# Function to clean old metrics
clean_old_metrics() {
  DAYS=${1:-30}
  
  echo -e "${YELLOW}🗑️  Cleaning metrics older than $DAYS days...${NC}"
  
  find "$METRICS_DIR" -name "build-*.json" -mtime +$DAYS -delete
  find "$METRICS_DIR" -name "build-report-*.txt" -mtime +$DAYS -delete
  
  echo -e "${GREEN}✅ Cleanup completed${NC}"
}

# Main execution
main() {
  case "${1:-stats}" in
    start)
      BUILD_ID=$(track_build_start)
      echo -e "${GREEN}✅ Build tracking started (ID: $BUILD_ID)${NC}"
      ;;
    end)
      DURATION=$(track_build_end "${2:-unknown}")
      if [ -n "$DURATION" ]; then
        echo -e "${GREEN}✅ Build completed in ${DURATION}s${NC}"
      fi
      ;;
    stats)
      get_build_stats
      ;;
    compare)
      compare_builds "$2" "$3"
      ;;
    report)
      generate_report
      ;;
    check)
      check_slow_builds "$2"
      ;;
    clean)
      clean_old_metrics "$2"
      ;;
    *)
      echo "Usage: $0 {start|end|stats|compare|report|check|clean}"
      echo ""
      echo "Commands:"
      echo "  start [build_type]  - Start tracking a build"
      echo "  end [build_type]    - End tracking and save metrics"
      echo "  stats               - Show build statistics"
      echo "  compare <id1> <id2> - Compare two builds"
      echo "  report              - Generate build report"
      echo "  check [threshold]   - Check for slow builds (default: 300s)"
      echo "  clean [days]        - Clean old metrics (default: 30 days)"
      exit 1
      ;;
  esac
}

# Run main function
main "$@"

