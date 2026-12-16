#!/bin/bash

set -e

cd "$(dirname "$0")/.."

BUILD_DATE=$(date '+%d.%m.%Y')
BUILD_TIME=$(date '+%H:%M')

flutter build apk --release \
  --dart-define=BUILD_DATE="$BUILD_DATE" \
  --dart-define=BUILD_TIME="$BUILD_TIME"
