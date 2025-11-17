#!/bin/bash
set -euo pipefail

echo "=== swapExactTokensForHBAR START ==="

RPC_URL="https://295.rpc.thirdweb.com"
PRIVATE_KEY="" # add your private key here

PROXY="0x66014312aD654fA2D8882fBb9d4Fd61fA29078d3"

TOKEN_IN="0x000000000000000000000000000000000006f89a"

PATH_TO_WHBAR="0x000000000000000000000000000000000006f89a0005dc0000000000000000000000000000000000163b5a"

FINAL_RECIPIENT="0xa1e786696fdaec18d096605fb628e97ea87c0918"
DEADLINE="1800000000"

AMOUNT_IN="700000"

MIN_TINYBAR="1"

if [[ -z "$PRIVATE_KEY" ]]; then
  echo "ERROR: PRIVATE_KEY missing"
  exit 1
fi

SENDER=$(cast wallet address --private-key "$PRIVATE_KEY")
echo "> Sender: $SENDER"

echo "> Proxy:            $PROXY"
echo "> TokenIn:          $TOKEN_IN"
echo "> AmountIn:         $AMOUNT_IN"
echo "> FinalRecipient:   $FINAL_RECIPIENT"
echo "> Deadline:         $DEADLINE"
echo "> MinTinybar:       $MIN_TINYBAR"
echo "> Path len:         ${#PATH_TO_WHBAR}"


ALLOWANCE=$(cast call "$TOKEN_IN" \
  "allowance(address,address)(uint256)" \
  "$SENDER" \
  "$PROXY" \
  --rpc-url "$RPC_URL")

echo "> Current allowance: $ALLOWANCE"


if (( ALLOWANCE < AMOUNT_IN )); then
  echo ">>> Allowance too low, approving..."

  APPROVE_AMOUNT=$AMOUNT_IN

  APPROVE_TX=$(cast send "$TOKEN_IN" \
    "approve(address,uint256)" \
    "$PROXY" \
    "$APPROVE_AMOUNT" \
    --rpc-url "$RPC_URL" \
    --private-key "$PRIVATE_KEY")

  echo ">>> APPROVE TX:"
  echo "$APPROVE_TX"
else
  echo ">>> Allowance OK"
fi

echo "=== Sending swapExactTokensForHBAR transaction ==="

TX=$(cast send "$PROXY" \
  "swapExactTokensForHBAR(address,uint256,bytes,address,uint256,uint256)" \
  "$TOKEN_IN" \
  "$AMOUNT_IN" \
  "$PATH_TO_WHBAR" \
  "$FINAL_RECIPIENT" \
  "$DEADLINE" \
  "$MIN_TINYBAR" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY")

echo "=== SWAP TX ==="
echo "$TX"

echo "=== DONE ==="
