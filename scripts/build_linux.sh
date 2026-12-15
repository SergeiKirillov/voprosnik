#!/bin/bash

set -e

BUILD_DATE=$(date '+%d.%m.%Y')
BUILD_TIME=$(date '+%H:%M')

flutter build linux --release \
  --dart-define=BUILD_DATE="$BUILD_DATE" \
  --dart-define=BUILD_TIME="$BUILD_TIME"
