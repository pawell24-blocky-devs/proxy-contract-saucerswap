#!/usr/bin/env bash
set -euo pipefail

RPC_URL="https://295.rpc.thirdweb.com"
PRIVATE_KEY="" # add your private key here

PROXY="0x66014312aD654fA2D8882fBb9d4Fd61fA29078d3"

TOKEN_IN="0x00000000000000000000000000000000000b2ad5"
TOKEN_OUT="0x00000000000000000000000000000000001647e8"

FEE="1500"
AMOUNT_IN="1000000"
AMOUNT_OUT_MINIMUM=1
RECIPIENT="0xa1e786696fdaec18d096605fb628e97ea87c0918"
DEADLINE="1800000000"


TOKEN_IN_STRIPPED=${TOKEN_IN#0x}
TOKEN_OUT_STRIPPED=${TOKEN_OUT#0x}

FEE_HEX=$(printf '%06x' "$FEE")

PATH_HEX="0x${TOKEN_IN_STRIPPED}${FEE_HEX}${TOKEN_OUT_STRIPPED}"

echo "PATH_HEX = $PATH_HEX"
echo

echo ">>> Approving TOKEN_IN for PROXY..."
cast send "$TOKEN_IN" \
  "approve(address,uint256)" \
  "$PROXY" \
  "$AMOUNT_IN" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"

echo
echo ">>> Approve done."
echo

echo ">>> Calling swapExactTokensForTokens on PROXY..."

cast send "$PROXY" \
  "swapExactTokensForTokens(address,uint256,bytes,address,uint256,uint256)" \
  "$TOKEN_IN" \
  "$AMOUNT_IN" \
  "$PATH_HEX" \
  "$RECIPIENT" \
  "$DEADLINE" \
  "$AMOUNT_OUT_MINIMUM" \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"

echo
echo ">>> Swap tx sent."
