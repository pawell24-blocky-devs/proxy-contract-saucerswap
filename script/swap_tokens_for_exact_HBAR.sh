#!/usr/bin/env bash
set -euo pipefail

echo "=== swapTokensForExactHBAR START ==="

RPC_URL="https://295.rpc.thirdweb.com"
PRIVATE_KEY="" # add your private key here

PROXY="0x66014312aD654fA2D8882fBb9d4Fd61fA29078d3"

TOKEN_IN="0x000000000000000000000000000000000006f89a"

WHBAR="0x0000000000000000000000000000000000163b5a"

FEE=1500

FINAL_RECIPIENT="0xa1e786696fdaec18d096605fb628e97ea87c0918"

DEADLINE=$(($(date +%s) + 600))

AMOUNT_OUT_TINYBAR="100000000" 

AMOUNT_IN_MAXIMUM="300000" 

TOKEN_IN_STRIPPED=${TOKEN_IN#0x}
WHBAR_STRIPPED=${WHBAR#0x}
FEE_HEX=$(printf '%06x' "$FEE")

PATH_REVERSED="0x${WHBAR_STRIPPED}${FEE_HEX}${TOKEN_IN_STRIPPED}"

SENDER=$(cast wallet address --private-key "$PRIVATE_KEY")
echo "> Sender:            $SENDER"
echo "> Proxy:             $PROXY"
echo "> TokenIn:           $TOKEN_IN"
echo "> WHBAR:             $WHBAR"
echo "> AmountInMaximum:   $AMOUNT_IN_MAXIMUM"
echo "> AmountOutTinybar:  $AMOUNT_OUT_TINYBAR"
echo "> FinalRecipient:    $FINAL_RECIPIENT"
echo "> Deadline:          $DEADLINE"
echo "> PathReversed:      $PATH_REVERSED"
echo "> PathReversed len:  ${#PATH_REVERSED}"

BAL=$(cast call "$TOKEN_IN" \
  "balanceOf(address)(uint256)" \
  "$SENDER" \
  --rpc-url "$RPC_URL")

echo "> Current balance TOKEN_IN: $BAL"

if (( BAL < AMOUNT_IN_MAXIMUM )); then
  echo "ERROR: Sender balance too low for maximum input"
  exit 1
fi

ALLOWANCE=$(cast call "$TOKEN_IN" \
  "allowance(address,address)(uint256)" \
  "$SENDER" \
  "$PROXY" \
  --rpc-url "$RPC_URL")

echo "> Current allowance: $ALLOWANCE"

if (( ALLOWANCE < AMOUNT_IN_MAXIMUM )); then
  echo ">>> Allowance too low, approving PROXY..."

  APPROVE_AMOUNT="1000000000000000000"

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

echo "=== Sending swapTokensForExactHBAR transaction ==="

TX=$(cast send "$PROXY" \
  "swapTokensForExactHBAR(address,uint256,bytes,address,uint256,uint256)" \
  "$TOKEN_IN" \
  "$AMOUNT_IN_MAXIMUM" \
  "$PATH_REVERSED" \
  "$FINAL_RECIPIENT" \
  "$DEADLINE" \
  "$AMOUNT_OUT_TINYBAR" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  -vvvv)

echo "=== SWAP TX ==="
echo "$TX"

echo "=== DONE ==="
