#!/usr/bin/env bash

set -eo pipefail

# Without this, xcodebuild buffers its output when piped and CI shows nothing until the step ends.
export NSUnbufferedIO=YES

# Configuration
IOS_VERSION="27.2"
SIMULATOR_NAME="iPhone 18 Pro"

# Function to print usage
usage() {
	echo "Usage: $0 <example>"
	echo "  simple      - Build the Simple example"
	echo "  storyboard  - Build the Storyboard example"
	echo "  test        - Run the AKSideMenu package tests"
	exit 1
}

# Validate arguments
if [ $# -eq 0 ]; then
	usage
fi

# Build function
build_example() {
	local example=$1
	local capitalized=$(echo "$example" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
	local project="AKSideMenuExamples/${capitalized}/AKSideMenu${capitalized}.xcodeproj"
	local scheme="AKSideMenu${capitalized}"
	
	echo "Building $example example..."
	xcodebuild -project "$project" \
	           -scheme "$scheme" \
	           -destination "platform=iOS Simulator,OS=$IOS_VERSION,name=$SIMULATOR_NAME" \
	           clean build 2>&1 | xcbeautify
}

# Test function
run_tests() {
	echo "Running AKSideMenu tests..."
	xcodebuild -scheme AKSideMenu-Package \
	           -destination "platform=iOS Simulator,OS=$IOS_VERSION,name=$SIMULATOR_NAME" \
	           test 2>&1 | xcbeautify
}

# Process arguments
case "$1" in
	simple|storyboard)
		build_example "$1"
		;;
	test)
		run_tests
		;;
	*)
		echo "Error: Unknown example '$1'"
		usage
		;;
esac           
