#!/bin/bash
set -euo pipefail

echo "=== HBAR → USDC SWAP START ==="

RPC_URL="https://295.rpc.thirdweb.com"

PROXY="0x66014312aD654fA2D8882fBb9d4Fd61fA29078d3"
ROUTER="0x00000000000000000000000000000000003c437a"
WHBAR="0x0000000000000000000000000000000000163b5a"
USDC="0x000000000000000000000000000000000006f89a"

SWAP_PATH="0x0000000000000000000000000000000000163b5a0005dc000000000000000000000000000000000006f89a"

RECIPIENT="0xa1e786696fdaec18d096605fb628e97ea87c0918"
DEADLINE="1800000000"
PRIVATE_KEY="" # add your private key here

AMOUNT_IN_WEI="1000000000000000000"
MIN_AMOUNT_OUT="10000"

if [[ -z "$PRIVATE_KEY" ]]; then
  echo "ERROR: PRIVATE_KEY missing"
  exit 1
fi

echo "RPC_URL:        $RPC_URL"
echo "PROXY:          $PROXY"
echo "SWAP_PATH:      $SWAP_PATH"
echo "RECIPIENT:      $RECIPIENT"
echo "AMOUNT_IN_WEI:  $AMOUNT_IN_WEI"
echo "MIN_AMOUNT_OUT: $MIN_AMOUNT_OUT"

echo "=== Sending transaction... ==="

TX=$(cast send "$PROXY" \
  "swapExactHBARForTokens(bytes,address,uint256,uint256)" \
  "$SWAP_PATH" \
  "$RECIPIENT" \
  "$DEADLINE" \
  "$MIN_AMOUNT_OUT" \
  --value "$AMOUNT_IN_WEI" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY")

echo "=== Transaction sent ==="
echo "$TX"

echo "=== DONE ==="
