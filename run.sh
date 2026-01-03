#!/bin/bash

SCHEME="Brolendar"
DEVICE="iPhone 17 Pro"
BUNDLE_ID="com.Kentin-Even.Brolendar"

echo "🔨 Building..."
xcodebuild -scheme $SCHEME \
  -destination "platform=iOS Simulator,name=$DEVICE" \
  -derivedDataPath ./build \
  clean build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
    
    # Fermez l'app si elle tourne déjà
    xcrun simctl terminate booted $BUNDLE_ID 2>/dev/null
    
    # Installez et lancez
    xcrun simctl install booted ./build/Build/Products/Debug-iphonesimulator/Brolendar.app
    xcrun simctl launch booted $BUNDLE_ID
    
    echo "🚀 App launched!"
else
    echo "❌ Build failed"
fi