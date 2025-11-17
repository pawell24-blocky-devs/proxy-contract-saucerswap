.PHONY: build test fork deploy fmt clean

RPC?=http://127.0.0.1:8545
SCRIPT?=script/DeployProxy.s.sol:DeployProxy

build:
	forge build

test:
	forge test -vv

fork:
	@[ -n "$$HEDERA_RPC_URL" ] || (echo "Set HEDERA_RPC_URL first"; exit 1)
	anvil --fork-url $$HEDERA_RPC_URL

deploy:
	@[ -f ".env" ] || (echo "Create and fill .env from .env.example"; exit 1)
	source .env && forge script $(SCRIPT) --rpc-url $(RPC) --broadcast -vv

fmt:
	forge fmt

clean:
	forge clean