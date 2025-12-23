#!/bin/bash

echo "=== S3 Audio File Debug ==="
echo "Testing: https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/H004.mp3"
echo ""

echo "1. Testing without CORS headers:"
curl -s -I "https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/H004.mp3" | grep -E "(HTTP|Content|Accept-Ranges)"

echo ""
echo "2. Testing with Origin header (CORS test):"
curl -s -I -H "Origin: http://localhost" "https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/H004.mp3" | grep -E "(HTTP|Access-Control)"

echo ""
echo "3. Testing with different Origin (Flutter often uses null origin):"
curl -s -I -H "Origin: null" "https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/H004.mp3" | grep -E "(HTTP|Access-Control)"

echo ""
echo "4. Testing byte-range support:"
curl -s -I -H "Range: bytes=0-1023" "https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/H004.mp3" | grep -E "(HTTP|Content-Range)"

echo ""
echo "5. Checking current CORS configuration:"
aws s3api get-bucket-cors --bucket fgb-hymn-audio --region us-east-1 2>/dev/null || echo "No CORS configuration found"
