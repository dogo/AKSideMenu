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
	echo "  boot        - Boot the test simulator (run it early in the background: a cold boot takes minutes on CI)"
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

# Boot function
boot_simulator() {
	local runtime="com.apple.CoreSimulator.SimRuntime.iOS-${IOS_VERSION//./-}"
	local udid=$(xcrun simctl list devices available -j | jq -r --arg rt "$runtime" --arg name "$SIMULATOR_NAME" '.devices[$rt][]? | select(.name == $name) | .udid' | head -1)
	if [ -z "$udid" ]; then
		echo "Error: no $SIMULATOR_NAME on iOS $IOS_VERSION"
		exit 1
	fi
	echo "Booting $SIMULATOR_NAME ($udid)..."
	xcrun simctl bootstatus "$udid" -b
}

# Process arguments
case "$1" in
	boot)
		boot_simulator
		;;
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
