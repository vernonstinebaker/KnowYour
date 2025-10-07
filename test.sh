#!/bin/bash
set -ex

################################################################################
# CONFIGURE YOUR ENVIRONMENT - (EDIT THESE VALUES)
################################################################################
export TART_HOME="/Volumes/ExtremePro/Workspace/tart/.tart"
REPO_URL="http://192.168.1.90:3000/vds/KnowYour.git"
################################################################################

# --- Mimic Gitea Actions Environment ---
GITEA_WORKSPACE=$(pwd)
GITEA_RUN_ID="local-exec-$$"
GITEA_SHA=$(git rev-parse HEAD)
VM_NAME="tahoe-xcode-${GITEA_RUN_ID}"
HOST_LOG_DIR="${GITEA_WORKSPACE}/vm-logs-host"

# --- Safety Cleanup Function ---
cleanup() {
  echo "--- 🧹 Performing Cleanup ---"
  tart stop "$VM_NAME" || echo "VM was not running."
  sleep 2
  tart delete "$VM_NAME" || echo "VM was already deleted."
  rm -f run_tests.sh
  rm -rf "$HOST_LOG_DIR"
  echo "✨ Cleanup complete"
}
trap cleanup EXIT

# --- Step 1: Clone VM ---
echo "--- 📥 Cloning VM: $VM_NAME ---"
tart clone ghcr.io/cirruslabs/macos-tahoe-xcode:latest "$VM_NAME"

# --- Step 2: Create Test Script ---
echo "--- 📝 Creating Test Script (run_tests.sh) ---"
cat > run_tests.sh <<'EOF'
#!/bin/bash
set -ex
# This script content will be executed INSIDE the VM
echo "📦 Cloning repository..."
rm -rf /tmp/knowyour || true
git clone "REPO_URL_PLACEHOLDER" /tmp/knowyour
cd /tmp/knowyour
git checkout "GITEA_SHA_PLACEHOLDER"

LOG_DIR="/tmp/vm-logs"
mkdir -p $LOG_DIR

echo "🧪 Running KnowYourCore unit tests..."
xcodebuild test -workspace KnowYourTeam.xcworkspace -scheme KnowYourCore -destination "platform=macOS" -resultBundlePath $LOG_DIR/core-test-results.xcresult | tee $LOG_DIR/core-test.log

echo "✅ All tests completed successfully"
EOF
sed -i '' "s|REPO_URL_PLACEHOLDER|$REPO_URL|g" run_tests.sh
sed -i '' "s|GITEA_SHA_PLACEHOLDER|$GITEA_SHA|g" run_tests.sh
chmod +x run_tests.sh

# --- Step 3: Start VM ---
echo "--- 🚀 Starting VM without Directory Mount ---"
nohup tart run --no-graphics "$VM_NAME" > /tmp/tart-run.log 2>&1 &
echo "✅ VM process launched in background."
sleep 10

# --- Step 4: Wait for VM Readiness ---
echo "--- ⏳ Waiting for VM to become responsive ---"
for i in {1..30}; do
  if tart exec "$VM_NAME" /bin/bash -c 'echo VM is responsive'; then
    echo "✅ VM is ready for commands."
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "❌ Timed out waiting for VM."
    cat /tmp/tart-run.log
    exit 1
  fi
  echo "Waiting... ($i/30)"
  sleep 10
done

################################################################################
# STEP 5: THE NEW SCRIPT EXECUTION METHOD
# Read the entire script into a variable and pass it to bash -c via tart exec.
################################################################################
echo "--- 🧪 Executing Script in VM via tart exec ---"
SCRIPT_CONTENT=$(cat run_tests.sh)
tart exec "$VM_NAME" /bin/bash -c "$SCRIPT_CONTENT"
echo "🏁 Script execution finished."

# --- Step 6: Copy Logs (This requires a second 'exec' call) ---
echo "--- 📊 Copying logs from VM to Host ---"
mkdir -p "$HOST_LOG_DIR"
# The 'tart exec' command for copying is more complex as it doesn't have a direct pipe.
# We will use base64 encoding to stream the tarball safely as text.
tart exec "$VM_NAME" -- tar -czf - -C /tmp/vm-logs . | base64 | base64 --decode | tar -xzf - -C "$HOST_LOG_DIR"
echo "✅ Logs copied."


# --- Step 7: Analyze Results ---
echo "--- 🔎 Verifying Test Results on Host ---"
if [ -f "$HOST_LOG_DIR/core-test.log" ]; then
  echo "✅ SUCCESS: Core test log was found in $HOST_LOG_DIR."
  tail -20 "$HOST_LOG_DIR/core-test.log"
else
  echo "❌ FAILURE: Core test log was NOT found."
  exit 1
fi

echo "--- 🎉 Local Test Completed Successfully! ---"
