#!/bin/bash
set -euo pipefail

echo "=== swapHBARForExactTokens START ==="

RPC_URL="https://295.rpc.thirdweb.com"
PRIVATE_KEY="" # add your private key here

PROXY="0x66014312aD654fA2D8882fBb9d4Fd61fA29078d3"

PATH_REVERSED="0x000000000000000000000000000000000006f89a0005dc0000000000000000000000000000000000163b5a"

RECIPIENT="0xa1e786696fdaec18d096605fb628e97ea87c0918"
DEADLINE="1800000000"

AMOUNT_OUT="10000"

AMOUNT_IN_MAXIMUM="1000000000000000000"

if [[ -z "$PRIVATE_KEY" ]]; then
  echo "ERROR: PRIVATE_KEY is not set in environment!"
  exit 1
fi

echo "> Proxy: $PROXY"
echo "> Recipient: $RECIPIENT"
echo "> Deadline: $DEADLINE"
echo "> AmountOut: $AMOUNT_OUT"
echo "> AmountInMaximum: $AMOUNT_IN_MAXIMUM"
echo "> PathReversed length: ${#PATH_REVERSED}"

echo "=== Sending swap transaction... ==="

TX=$(cast send "$PROXY" \
  "swapHBARForExactTokens(bytes,address,uint256,uint256,uint256)" \
  "$PATH_REVERSED" \
  "$RECIPIENT" \
  "$DEADLINE" \
  "$AMOUNT_OUT" \
  "$AMOUNT_IN_MAXIMUM" \
  --value "$AMOUNT_IN_MAXIMUM" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"
)

echo "=== Transaction broadcasted ==="
echo "$TX"

echo "=== DONE ==="
