#!/usr/bin/env bash
set -euo pipefail

echo "=== swapTokensForExactTokens START ==="

RPC_URL="https://295.rpc.thirdweb.com"
PRIVATE_KEY="" # add your private key here

PROXY="0x66014312aD654fA2D8882fBb9d4Fd61fA29078d3"

TOKEN_IN="0x00000000000000000000000000000000000b2ad5"
TOKEN_OUT="0x00000000000000000000000000000000001647e8"

FEE=1500

AMOUNT_IN_MAXIMUM=100000
AMOUNT_OUT=10000

RECIPIENT="0xa1e786696fdaec18d096605fb628e97ea87c0918"
DEADLINE=1800000000

if [[ -z "$PRIVATE_KEY" ]]; then
  echo "ERROR: PRIVATE_KEY is empty"
  exit 1
fi

if [[ -z "$RPC_URL" ]]; then
  echo "ERROR: RPC_URL is empty"
  exit 1
fi

SENDER=$(cast wallet address --private-key "$PRIVATE_KEY")
echo "> Sender:           $SENDER"
echo "> Proxy:            $PROXY"
echo "> TokenIn:          $TOKEN_IN"
echo "> TokenOut:         $TOKEN_OUT"
echo "> Fee:              $FEE"
echo "> AmountInMaximum:  $AMOUNT_IN_MAXIMUM"
echo "> AmountOut:        $AMOUNT_OUT"
echo "> Recipient:        $RECIPIENT"
echo "> Deadline:         $DEADLINE"
echo

TOKEN_IN_STRIPPED=${TOKEN_IN#0x}
TOKEN_OUT_STRIPPED=${TOKEN_OUT#0x}

FEE_HEX=$(printf '%06x' "$FEE")

PATH_REVERSED_HEX="0x${TOKEN_OUT_STRIPPED}${FEE_HEX}${TOKEN_IN_STRIPPED}"

echo "> PATH_REVERSED_HEX: $PATH_REVERSED_HEX"
echo "> Path length:       ${#PATH_REVERSED_HEX}"
echo

echo ">>> Approving TOKEN_IN for PROXY up to amountInMaximum..."

APPROVE_TX=$(cast send "$TOKEN_IN" \
  "approve(address,uint256)" \
  "$PROXY" \
  "$AMOUNT_IN_MAXIMUM" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY")

echo ">>> APPROVE TX:"
echo "$APPROVE_TX"
echo

echo ">>> Calling swapTokensForExactTokens on PROXY..."

SWAP_TX=$(cast send "$PROXY" \
  "swapTokensForExactTokens(address,uint256,bytes,address,uint256,uint256)" \
  "$TOKEN_IN" \
  "$AMOUNT_IN_MAXIMUM" \
  "$PATH_REVERSED_HEX" \
  "$RECIPIENT" \
  "$DEADLINE" \
  "$AMOUNT_OUT" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY")

echo
echo ">>> SWAP TX:"
echo "$SWAP_TX"

echo
echo "=== SwapTokensForExactTokens DONE ==="
