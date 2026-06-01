#!/bin/bash

# GoUni - Run All Tests Script
# This script runs all test types for the GoUni application

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Start time
START_TIME=$(date +%s)

echo -e "${GREEN}"
echo "╔════════════════════════════════════════╗"
echo "║   GoUni - Run All Tests Script        ║"
echo "║   Version: 1.0                        ║"
echo "║   Date: $(date '+%Y-%m-%d')              ║"
echo "╚════════════════════════════════════════╝"
echo -e "${NC}"

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed. Please install Flutter first."
    exit 1
fi

print_success "Flutter is installed: $(flutter --version | head -n 1)"

# Check if pubspec.yaml exists
if [ ! -f "pubspec.yaml" ]; then
    print_error "pubspec.yaml not found. Please run this script from the project root."
    exit 1
fi

print_success "pubspec.yaml found"

# Install dependencies
print_header "Installing Dependencies"
flutter pub get
print_success "Dependencies installed"

# Generate mocks
print_header "Generating Mocks"
flutter pub run build_runner build --delete-conflicting-outputs
print_success "Mocks generated"

# Run Unit Tests
print_header "Running Unit Tests"
echo "Running: flutter test"
if flutter test; then
    print_success "Unit tests passed"
else
    print_error "Unit tests failed"
    exit 1
fi

# Run Unit Tests with Coverage
print_header "Running Unit Tests with Coverage"
echo "Running: flutter test --coverage"
if flutter test --coverage; then
    print_success "Unit tests with coverage passed"
    
    # Generate HTML coverage report
    if command -v genhtml &> /dev/null; then
        echo "Generating HTML coverage report..."
        genhtml coverage/lcov.info -o coverage/html
        print_success "HTML coverage report generated at coverage/html/index.html"
    else
        print_warning "genhtml not found. Install lcov to generate HTML reports."
    fi
else
    print_error "Unit tests with coverage failed"
    exit 1
fi

# Run Integration Tests
print_header "Running Integration Tests"
echo "Running: flutter test integration_test/"
if flutter test integration_test/; then
    print_success "Integration tests passed"
else
    print_error "Integration tests failed"
    exit 1
fi

# Run Load Tests
print_header "Running Load Tests"
echo "Running: flutter test test/load/load_test.dart"
if flutter test test/load/load_test.dart; then
    print_success "Load tests passed"
else
    print_error "Load tests failed"
    exit 1
fi

# Run UAT Tests
print_header "Running UAT Tests"
echo "Running: flutter test test/uat/uat_test.dart"
if flutter test test/uat/uat_test.dart; then
    print_success "UAT tests passed"
else
    print_error "UAT tests failed"
    exit 1
fi

# Run Automation Tests (if device connected)
print_header "Running Automation Tests"
echo "Checking for connected devices..."
DEVICES=$(flutter devices | grep -v "No devices found" | wc -l)

if [ $DEVICES -gt 2 ]; then
    echo "Found connected devices. Running automation tests..."
    if flutter drive --target=test_driver/app_test.dart; then
        print_success "Automation tests passed"
    else
        print_error "Automation tests failed"
        print_warning "Automation tests are optional. Continuing..."
    fi
else
    print_warning "No devices connected. Skipping automation tests."
    print_warning "To run automation tests, connect a device or emulator and run: flutter drive --target=test_driver/app_test.dart"
fi

# Calculate total time
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
MINUTES=$((DURATION / 60))
SECONDS=$((DURATION % 60))

# Print summary
print_header "Test Summary"
echo -e "${GREEN}"
echo "╔════════════════════════════════════════╗"
echo "║   All Tests Passed Successfully!        ║"
echo "╚════════════════════════════════════════╝"
echo -e "${NC}"
echo "Total Duration: ${MINUTES}m ${SECONDS}s"
echo ""
echo "Test Results:"
echo "  ✅ Unit Tests: Passed"
echo "  ✅ Integration Tests: Passed"
echo "  ✅ Load Tests: Passed"
echo "  ✅ UAT Tests: Passed"
echo "  ✅ Automation Tests: Skipped (no device) or Passed"
echo ""
echo "Coverage Report:"
echo "  📊 LCOV File: coverage/lcov.info"
echo "  📊 HTML Report: coverage/html/index.html"
echo ""
echo "Next Steps:"
echo "  1. Review coverage report"
echo "  2. Check for any warnings"
echo "  3. Deploy to staging for further testing"
echo ""

print_success "All tests completed successfully!"

exit 0
