#!/bin/bash
set -euo pipefail

embedded_profile=build/macos/Build/Products/Debug/soletheia.app/Contents/embedded.provisionprofile

has_current_profile() {
  local plist uuid expiration directory
  [[ -f "$embedded_profile" ]] || return 1
  plist=$(security cms -D -i "$embedded_profile") || return 1
  expiration=$(plutil -extract ExpirationDate raw -o - - <<< "$plist") || return 1
  [[ "$expiration" > "$(date -u +%Y-%m-%dT%H:%M:%SZ)" ]] || return 1
  uuid=$(plutil -extract UUID raw -o - - <<< "$plist") || return 1

  for directory in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" \
                   "$HOME/Library/MobileDevice/Provisioning Profiles"; do
    if cmp -s "$embedded_profile" "$directory/$uuid.provisionprofile"; then
      return 0
    fi
  done
  return 1
}

if has_current_profile; then
  exit 0
fi

flutter build macos --debug --config-only
exec xcodebuild -quiet -workspace macos/Runner.xcworkspace -scheme Runner \
  -configuration Debug -destination "platform=macOS,arch=$(uname -m)" \
  -derivedDataPath build/macos -allowProvisioningUpdates build
